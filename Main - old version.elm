module Main exposing (main)

{-| An interactive demo of a Binary Search Tree (BST) of Int values.

    You can:
      - Insert a number
      - Remove a number
      - Insert a batch of sample data at once
      - Highlight the even-valued nodes
      - Clear the tree

    Throughout this file you'll see comments pointing out where we use
    List.map, List.filter, and List.foldl (Elm's built-in "reduce"), and
    - importantly - where we *can't* use them directly and have to write
    our own recursion instead.
-}

import Browser
import Html exposing (Html, button, div, h1, input, label, p, text)
import Html.Attributes exposing (checked, placeholder, style, type_, value)
import Html.Events exposing (onClick, onInput)
import Svg exposing (Svg, circle, g, line, svg, text_)
import Svg.Attributes as SvgAttr



-- TREE TYPE ------------------------------------------------------------------


{-| A binary search tree of Int values.

    `Empty` represents an empty tree, or an empty "slot" where a child
    could be.

    `Node left value right` is a node holding one value, with its left
    subtree (all values smaller than `value`) and its right subtree (all
    values bigger than `value`).

    This is a *recursive* type: a Tree is defined in terms of smaller
    Trees. That's why almost every function below that works on a Tree
    is also recursive - there's no way to avoid it, because the built-in
    List.map / List.filter / List.foldl only know how to walk over a
    List, not over this custom shape. We *do* use them, but only after
    we've turned a Tree into a List (see `toList` below).
-}
type Tree
    = Empty
    | Node Tree Int Tree



-- INSERT -----------------------------------------------------------------


{-| Insert a value into the tree, keeping the BST ordering property:
    everything in a left subtree is smaller than the node's value,
    everything in a right subtree is bigger.

    This is plain structural recursion: at each Node we decide "go left",
    "go right", or "we're already here, nothing to do", and rebuild the
    tree with the new value inserted in the right spot.
-}
insert : Int -> Tree -> Tree
insert value tree =
    case tree of
        Empty ->
            Node Empty value Empty

        Node left v right ->
            if value < v then
                Node (insert value left) v right

            else if value > v then
                Node left v (insert value right)

            else
                -- value already exists in the tree; we don't store duplicates
                tree



-- REMOVE -----------------------------------------------------------------


{-| Remove a value from the tree, if it's present.

    There are three cases once we find the node to remove:
      1. It has no children       -> just delete it (replace with Empty)
      2. It has one child         -> the node is replaced by that child
      3. It has two children      -> we can't just delete it (that would
         orphan both subtrees), so instead we copy in the *smallest*
         value from the right subtree (its "in-order successor"), and
         then remove that value from the right subtree instead. The
         result is still a valid BST.
-}
remove : Int -> Tree -> Tree
remove value tree =
    case tree of
        Empty ->
            Empty

        Node left v right ->
            if value < v then
                Node (remove value left) v right

            else if value > v then
                Node left v (remove value right)

            else
                -- This is the node to remove.
                case ( left, right ) of
                    ( Empty, Empty ) ->
                        Empty

                    ( Empty, _ ) ->
                        right

                    ( _, Empty ) ->
                        left

                    ( _, _ ) ->
                        let
                            successor =
                                minValue right
                        in
                        Node left successor (remove successor right)


{-| The smallest value in a (non-empty) tree: keep following the left
    child until there isn't one.
-}
minValue : Tree -> Int
minValue tree =
    case tree of
        Empty ->
            -- Only called on non-empty trees in this program, but Elm's
            -- type system requires every case to return an Int.
            0

        Node Empty v _ ->
            v

        Node left _ _ ->
            minValue left



-- QUERIES ------------------------------------------------------------------


{-| Is this value already in the tree? -}
contains : Int -> Tree -> Bool
contains value tree =
    case tree of
        Empty ->
            False

        Node left v right ->
            if value == v then
                True

            else if value < v then
                contains value left

            else
                contains value right


{-| In-order traversal: visit left subtree, then this node, then right
    subtree. For a BST this always produces the values in ascending
    sorted order.

    Note: this *has* to be written as its own recursive function. There
    is no built-in List function that can do this for us, because
    List.map/filter/foldl only operate on values that are *already* in a
    List - our data isn't a List yet, it's a Tree, and turning a Tree
    into a List in the right order is exactly the job this function
    does.
-}
toList : Tree -> List Int
toList tree =
    case tree of
        Empty ->
            []

        Node left v right ->
            toList left ++ [ v ] ++ toList right


{-| Number of nodes in the tree.

    We could write this directly with recursion (Empty -> 0,
    Node l _ r -> 1 + size l + size r), and that's a perfectly good
    approach. But here's an alternative that shows how, once we have a
    List (via toList), we get built-in List functions "for free":
    List.length walks the list and counts its elements - internally,
    something very similar to a fold.
-}
size : Tree -> Int
size tree =
    List.length (toList tree)


{-| Height of the tree: 0 for an empty tree, otherwise 1 + the taller of
    the two subtrees. This has to stay recursive - there's no list
    involved here at all, just the shape of the tree itself.
-}
height : Tree -> Int
height tree =
    case tree of
        Empty ->
            0

        Node left _ right ->
            1 + max (height left) (height right)


{-| Sum of every value in the tree.

    Here's our first real use of List.foldl. First we flatten the tree
    into a List with toList. Then:

        List.foldl (+) 0 [ 3, 1, 2 ]

    walks the list left-to-right, building up a running total:
    ((0 + 3) + 1) + 2. The first argument, (+), is the "combine"
    function; the second argument, 0, is the starting value; the third
    is the list to fold over. foldl is Elm's general-purpose "reduce a
    list down to one value" tool.
-}
sumValues : Tree -> Int
sumValues tree =
    List.foldl (+) 0 (toList tree)


{-| Every even value stored in the tree, using List.filter.

    List.filter takes a function that returns True/False for a single
    element, and keeps only the elements it says True for:

        List.filter isEven [ 1, 2, 3, 4 ] == [ 2, 4 ]

    `modBy 2 v == 0` is how you test "is v even?" in Elm.
-}
evenValues : Tree -> List Int
evenValues tree =
    List.filter (\v -> modBy 2 v == 0) (toList tree)



-- BUILDING A TREE FROM A LIST OF VALUES --------------------------------------


{-| Insert every value from a list into a tree, one after another.

    This is our second use of List.foldl, and it has exactly the same
    shape as sumValues above - only the accumulator is a Tree instead of
    an Int:

        List.foldl insert tree values

    starts with `tree`, and for each value `v` in `values` (left to
    right) replaces the accumulator with `insert v accumulator`. By the
    time foldl has walked the whole list, every value has been inserted.
-}
fromList : List Int -> Tree -> Tree
fromList values tree =
    List.foldl insert tree values


sampleValues : List Int
sampleValues =
    [ 50, 30, 70, 20, 40, 60, 80, 10, 25, 65, 90 ]



-- LAYOUT: turning a Tree into on-screen positions -----------------------------


{-| A node or empty child slot once we've decided where to draw it. -}
type alias PositionedNode =
    { x : Float
    , y : Float
    , value : Maybe Int
    }


{-| A single point in space (used for the ends of the lines connecting a
    parent to its children).
-}
type alias Point =
    { x : Float
    , y : Float
    }


{-| A line from a parent node's position to one of its children's
    positions.
-}
type alias Edge =
    { from : Point
    , to : Point
    }


horizontalSpacing : Float
horizontalSpacing =
    60


verticalSpacing : Float
verticalSpacing =
    70


{-| Walk the tree once, deciding on-screen coordinates for every node and
    every parent-child connecting line.

    x position: we do an in-order traversal (left, self, right) and hand
    out horizontal "slots" 0, 1, 2, ... as we go. Because in-order
    traversal of a BST visits values in sorted order, and every node
    gets its own increasing slot number, no two nodes can ever end up in
    the same horizontal position - the tree can never overlap itself,
    no matter its shape.

    y position: just the node's depth (root = 0, its children = 1, ...).

    Why not List.foldl here? Because we're not walking an existing List
    - we're walking a Tree and *building* two Lists (of nodes and of
    edges) as we go, while also threading a running slot-counter from
    the left subtree into the right subtree, and reporting this
    subtree's own root position back up to whoever called us (so they
    can draw a line down to it). That's more state than a simple fold
    passes around, so this is written as its own explicit recursive
    function instead.
-}
buildLayout : Int -> Int -> Tree -> ( Int, Maybe Point, List PositionedNode, List Edge )
buildLayout startSlot depth tree =
    case tree of
        Empty ->
            ( startSlot, Nothing, [], [] )

        Node left v right ->
            let
                ( afterLeftSlot, leftRoot, leftNodes, leftEdges ) =
                    buildLayout startSlot (depth + 1) left

                thisSlot =
                    afterLeftSlot

                thisPoint =
                    { x = toFloat thisSlot * horizontalSpacing
                    , y = toFloat depth * verticalSpacing
                    }

                leftPlaceholder =
                    case left of
                        Empty ->
                            let
                                placeholderPoint =
                                    { x = thisPoint.x - (horizontalSpacing / 2)
                                    , y = thisPoint.y + verticalSpacing
                                    }
                            in
                            ( [ { x = placeholderPoint.x, y = placeholderPoint.y, value = Nothing } ]
                            , [ { from = thisPoint, to = placeholderPoint } ]
                            )

                        _ ->
                            ( [], [] )

                ( afterRightSlot, rightRoot, rightNodes, rightEdges ) =
                    buildLayout (thisSlot + 1) (depth + 1) right

                rightPlaceholder =
                    case right of
                        Empty ->
                            let
                                placeholderPoint =
                                    { x = thisPoint.x + (horizontalSpacing / 2)
                                    , y = thisPoint.y + verticalSpacing
                                    }
                            in
                            ( [ { x = placeholderPoint.x, y = placeholderPoint.y, value = Nothing } ]
                            , [ { from = thisPoint, to = placeholderPoint } ]
                            )

                        _ ->
                            ( [], [] )

                edgeToLeft =
                    case leftRoot of
                        Just p ->
                            [ { from = thisPoint, to = p } ]

                        Nothing ->
                            []

                edgeToRight =
                    case rightRoot of
                        Just p ->
                            [ { from = thisPoint, to = p } ]

                        Nothing ->
                            []

                thisNode =
                    { x = thisPoint.x, y = thisPoint.y, value = Just v }

                ( leftPlaceholderNodes, leftPlaceholderEdges ) =
                    leftPlaceholder

                ( rightPlaceholderNodes, rightPlaceholderEdges ) =
                    rightPlaceholder
            in
            ( afterRightSlot
            , Just thisPoint
            , leftNodes ++ [ thisNode ] ++ rightNodes ++ leftPlaceholderNodes ++ rightPlaceholderNodes
            , leftEdges ++ edgeToLeft ++ leftPlaceholderEdges ++ rightEdges ++ edgeToRight ++ rightPlaceholderEdges
            )


layoutTree : Tree -> ( List PositionedNode, List Edge )
layoutTree tree =
    let
        ( _, _, nodes, edges ) =
            buildLayout 0 0 tree
    in
    ( nodes, edges )



-- MODEL ----------------------------------------------------------------------


type alias Model =
    { tree : Tree
    , inputText : String
    , message : String
    , highlightEven : Bool
    }


init : Model
init =
    { tree = Empty
    , inputText = ""
    , message = "Enter a number and press Insert to begin."
    , highlightEven = False
    }



-- UPDATE -----------------------------------------------------------------


type Msg
    = SetInput String
    | InsertValue
    | RemoveValue
    | ResetTree
    | InsertSample
    | ToggleHighlightEven


update : Msg -> Model -> Model
update msg model =
    case msg of
        SetInput newText ->
            { model | inputText = newText }

        InsertValue ->
            case String.toInt model.inputText of
                Just n ->
                    { model
                        | tree = insert n model.tree
                        , inputText = ""
                        , message = "Inserted " ++ String.fromInt n ++ "."
                    }

                Nothing ->
                    { model | message = "\"" ++ model.inputText ++ "\" is not a whole number." }

        RemoveValue ->
            case String.toInt model.inputText of
                Just n ->
                    if contains n model.tree then
                        { model
                            | tree = remove n model.tree
                            , inputText = ""
                            , message = "Removed " ++ String.fromInt n ++ "."
                        }

                    else
                        { model | message = String.fromInt n ++ " is not in the tree." }

                Nothing ->
                    { model | message = "\"" ++ model.inputText ++ "\" is not a whole number." }

        ResetTree ->
            { model | tree = Empty, message = "Tree cleared." }

        InsertSample ->
            { model
                | tree = fromList sampleValues model.tree

                -- Another use of List.map: turn each Int in sampleValues
                -- into a String, so we can join them for the message.
                , message = "Inserted sample data: " ++ String.join ", " (List.map String.fromInt sampleValues)
            }

        ToggleHighlightEven ->
            { model | highlightEven = not model.highlightEven }



-- VIEW -----------------------------------------------------------------------


view : Model -> Html Msg
view model =
    div [ style "font-family" "sans-serif", style "padding" "20px" ]
        [ h1 [] [ text "Binary Search Tree Demo" ]
        , viewControls model
        , viewHighlightToggle model
        , viewMessage model
        , viewStats model
        , viewTree model
        ]


viewControls : Model -> Html Msg
viewControls model =
    div []
        [ input
            [ placeholder "Enter a number"
            , value model.inputText
            , onInput SetInput
            ]
            []
        , button [ onClick InsertValue ] [ text "Insert" ]
        , button [ onClick RemoveValue ] [ text "Remove" ]
        , button [ onClick InsertSample ] [ text "Insert Sample Data" ]
        , button [ onClick ResetTree ] [ text "Clear Tree" ]
        ]


viewHighlightToggle : Model -> Html Msg
viewHighlightToggle model =
    div [ style "margin-top" "10px" ]
        [ label []
            [ input
                [ type_ "checkbox"
                , checked model.highlightEven
                , onClick ToggleHighlightEven
                ]
                []
            , text " Highlight even values"
            ]
        ]


viewMessage : Model -> Html Msg
viewMessage model =
    p [] [ text model.message ]


viewStats : Model -> Html Msg
viewStats model =
    p []
        [ text
            ("Size: "
                ++ String.fromInt (size model.tree)
                ++ "   Height: "
                ++ String.fromInt (height model.tree)
                ++ "   Sum: "
                ++ String.fromInt (sumValues model.tree)
            )
        ]


nodeRadius : Float
nodeRadius =
    20


{-| Draw the tree itself as an SVG picture. -}
viewTree : Model -> Html Msg
viewTree model =
    let
        ( nodes, edges ) =
            layoutTree model.tree

        evenSet =
            if model.highlightEven then
                evenValues model.tree

            else
                []

        ( xOffset, svgWidth ) =
            treeBounds nodes

        displayWidth =
            min 1000 svgWidth

        svgHeight =
            max 200 ((toFloat (height model.tree + 1) * verticalSpacing) + 80)

        edgeElements =
            List.map (viewEdge xOffset) edges

        nodeElements =
            List.map (viewNode evenSet xOffset) nodes
    in
    svg
        [ SvgAttr.width (String.fromFloat displayWidth)
        , SvgAttr.height (String.fromFloat svgHeight)
        , SvgAttr.viewBox ("0 0 " ++ String.fromFloat svgWidth ++ " " ++ String.fromFloat svgHeight)
        , SvgAttr.attribute "style" "max-width: 100%; height: auto;"
        ]
        (edgeElements ++ nodeElements)


treeBounds : List PositionedNode -> ( Float, Float )
treeBounds nodes =
    let
        xs = List.map .x nodes

        minX =
            Maybe.withDefault 0 (List.minimum xs)

        maxX =
            Maybe.withDefault 0 (List.maximum xs)

        width =
            max 400 (maxX - minX + 80)
    in
    ( 40 - minX, width )


viewEdge : Float -> Edge -> Svg Msg
viewEdge xOffset edge =
    line
        [ SvgAttr.x1 (String.fromFloat (edge.from.x + xOffset))
        , SvgAttr.y1 (String.fromFloat (edge.from.y + 40))
        , SvgAttr.x2 (String.fromFloat (edge.to.x + xOffset))
        , SvgAttr.y2 (String.fromFloat (edge.to.y + 40))
        , SvgAttr.stroke "gray"
        , SvgAttr.strokeWidth "2"
        ]
        []


viewNode : List Int -> Float -> PositionedNode -> Svg Msg
viewNode evenSet xOffset node =
    let
        cx =
            String.fromFloat (node.x + xOffset)

        cy =
            String.fromFloat (node.y + 40)
    in
    case node.value of
        Just value ->
            let
                isEven =
                    List.member value evenSet

                fillColor =
                    if isEven then
                        "orange"

                    else
                        "steelblue"
            in
            g []
                [ circle
                    [ SvgAttr.cx cx
                    , SvgAttr.cy cy
                    , SvgAttr.r (String.fromFloat nodeRadius)
                    , SvgAttr.fill fillColor
                    , SvgAttr.stroke "black"
                    , SvgAttr.strokeWidth "2"
                    ]
                    []
                , text_
                    [ SvgAttr.x cx
                    , SvgAttr.y (String.fromFloat (node.y + 45))
                    , SvgAttr.textAnchor "middle"
                    , SvgAttr.fill "white"
                    ]
                    [ Svg.text (String.fromInt value) ]
                ]

        Nothing ->
            g []
                [ circle
                    [ SvgAttr.cx cx
                    , SvgAttr.cy cy
                    , SvgAttr.r (String.fromFloat nodeRadius)
                    , SvgAttr.fill "white"
                    , SvgAttr.stroke "darkgray"
                    , SvgAttr.strokeWidth "2"
                    , SvgAttr.strokeDasharray "5,5"
                    ]
                    []
                ]



-- MAIN -----------------------------------------------------------------------


main : Program () Model Msg
main =
    Browser.sandbox
        { init = init
        , update = update
        , view = view
        }
