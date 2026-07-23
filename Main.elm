module Main exposing (main)

{-| An interactive demo of a Binary Search Tree (BST) of Int values.

    You can:
      - Insert a number
      - Remove a number
      - Insert a small batch of sample data at once
      - Insert a large balanced batch (128 values) to show a tree of
        height 8, to demonstrate that nodes never overlap horizontally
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


{-| Build a *balanced* tree directly from a sorted list of values, by
    always picking the middle element as the root of each (sub)list.
    This is the classic "sorted array/list -> balanced BST" recipe.

    We use this only to build a demo tree that is deep enough (height 8)
    to prove the on-screen layout never overlaps horizontally, no matter
    how wide the tree gets - a naive `fromList` on a sorted range would
    instead degenerate into a straight line with height == length.

    128 values through this function gives a tree whose height is
    exactly 8 (2^7 = 128 < 129 <= 2^8 = 256), which is the minimum you'd
    need for a *balanced* (i.e. horizontally wide) tree of that height.
-}
buildBalanced : List Int -> Tree
buildBalanced sortedValues =
    case sortedValues of
        [] ->
            Empty

        _ ->
            let
                midIndex =
                    List.length sortedValues // 2

                leftValues =
                    List.take midIndex sortedValues

                rightValues =
                    List.drop (midIndex + 1) sortedValues

                midValue =
                    -- Safe: sortedValues is non-empty here, so `midIndex`
                    -- is always a valid index into it.
                    List.drop midIndex sortedValues
                        |> List.head
                        |> Maybe.withDefault 0
            in
            Node (buildBalanced leftValues) midValue (buildBalanced rightValues)


{-| 128 sequential values, used only to build the height-8 demo tree
    above via `buildBalanced`.
-}
heightEightDemoValues : List Int
heightEightDemoValues =
    List.range 1 128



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


{-| The result of `buildLayout`: the next available horizontal slot,
    the position of the root of this subtree (if any), and the lists of
    positioned nodes and edges.

    We use a record instead of a 4-tuple because Elm only allows tuples
    of size 2 or 3, and records are clearer anyway.
-}
type alias LayoutResult =
    { nextSlot : Int
    , rootPoint : Maybe Point
    , nodes : List PositionedNode
    , edges : List Edge
    }


horizontalSpacing : Float
horizontalSpacing =
    50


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
    no matter its shape or its height. This is what guarantees the
    "height 8 without overlapping" requirement structurally, rather than
    by trial and error.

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
buildLayout : Int -> Int -> Tree -> LayoutResult
buildLayout startSlot depth tree =
    case tree of
        Empty ->
            { nextSlot = startSlot
            , rootPoint = Nothing
            , nodes = []
            , edges = []
            }

        Node left v right ->
            let
                leftResult =
                    buildLayout startSlot (depth + 1) left

                thisSlot =
                    leftResult.nextSlot

                thisPoint =
                    { x = toFloat thisSlot * horizontalSpacing
                    , y = toFloat depth * verticalSpacing
                    }

                ( leftPlaceholderNodes, leftPlaceholderEdges ) =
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

                rightResult =
                    buildLayout (thisSlot + 1) (depth + 1) right

                ( rightPlaceholderNodes, rightPlaceholderEdges ) =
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
                    case leftResult.rootPoint of
                        Just p ->
                            [ { from = thisPoint, to = p } ]

                        Nothing ->
                            []

                edgeToRight =
                    case rightResult.rootPoint of
                        Just p ->
                            [ { from = thisPoint, to = p } ]

                        Nothing ->
                            []

                thisNode =
                    { x = thisPoint.x, y = thisPoint.y, value = Just v }
            in
            { nextSlot = rightResult.nextSlot
            , rootPoint = Just thisPoint
            , nodes =
                leftResult.nodes
                ++ [ thisNode ]
                ++ rightResult.nodes
                ++ leftPlaceholderNodes
                ++ rightPlaceholderNodes
            , edges =
                leftResult.edges
                ++ edgeToLeft
                ++ leftPlaceholderEdges
                ++ rightResult.edges
                ++ edgeToRight
                ++ rightPlaceholderEdges
            }


layoutTree : Tree -> ( List PositionedNode, List Edge )
layoutTree tree =
    let
        { nodes, edges } =
            buildLayout 0 0 tree
    in
    ( nodes, edges )


treeBounds : List PositionedNode -> ( Float, Float )
treeBounds nodes =
    let
        xs =
            List.map .x nodes

        minX =
            Maybe.withDefault 0 (List.minimum xs)

        maxX =
            Maybe.withDefault 0 (List.maximum xs)

        width =
            max 400 (maxX - minX + 80)
    in
    ( 40 - minX, width )


{-| Everything the view needs in order to draw the tree, computed once
    up front so that the individual view functions below can each stay
    small and stay focused purely on turning already-known numbers into
    Svg - no layout maths mixed in with rendering.
-}
type alias TreeLayout =
    { nodes : List PositionedNode
    , edges : List Edge
    , xOffset : Float
    , svgWidth : Float
    , svgHeight : Float
    }


computeTreeLayout : Tree -> TreeLayout
computeTreeLayout tree =
    let
        ( nodes, edges ) =
            layoutTree tree

        ( xOffset, svgWidth ) =
            treeBounds nodes
    in
    { nodes = nodes
    , edges = edges
    , xOffset = xOffset
    , svgWidth = svgWidth
    , svgHeight = max 200 ((toFloat (height tree + 1) * verticalSpacing) + 80)
    }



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
    | InsertHeightEightDemo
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

        InsertHeightEightDemo ->
            { model
                | tree = buildBalanced heightEightDemoValues
                , message =
                    "Replaced tree with a balanced demo of "
                        ++ String.fromInt (List.length heightEightDemoValues)
                        ++ " values (height "
                        ++ String.fromInt (height (buildBalanced heightEightDemoValues))
                        ++ "). Scroll the tree area sideways - notice nothing overlaps."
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
        , viewTreeSection model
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
        , button [ onClick InsertHeightEightDemo ] [ text "Insert Height-8 Demo (128 values)" ]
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
    18


{-| The tree area: a horizontally-scrollable box containing the SVG
    picture. Scrolling (rather than squashing everything to fit a fixed
    width) is what lets a height-8, 128-node tree stay fully readable
    without any of its nodes visually overlapping.
-}
viewTreeSection : Model -> Html Msg
viewTreeSection model =
    let
        layout =
            computeTreeLayout model.tree

        evenSet =
            if model.highlightEven then
                evenValues model.tree

            else
                []
    in
    div
        [ style "overflow-x" "auto"
        , style "border" "1px solid #ccc"
        , style "margin-top" "10px"
        ]
        [ viewTreeSvg evenSet layout ]


{-| Draw the tree itself as an SVG picture, from an already-computed
    layout - this function only turns numbers into shapes, it does no
    layout maths of its own.
-}
viewTreeSvg : List Int -> TreeLayout -> Svg Msg
viewTreeSvg evenSet layout =
    svg
        [ SvgAttr.width (String.fromFloat layout.svgWidth)
        , SvgAttr.height (String.fromFloat layout.svgHeight)
        , SvgAttr.viewBox
            ("0 0 " ++ String.fromFloat layout.svgWidth ++ " " ++ String.fromFloat layout.svgHeight)
        ]
        (List.map (viewEdge layout.xOffset) layout.edges
            ++ List.map (viewNode evenSet layout.xOffset) layout.nodes
        )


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


{-| Dispatch to a filled-node or empty-slot drawing, depending on
    whether this position actually holds a value.
-}
viewNode : List Int -> Float -> PositionedNode -> Svg Msg
viewNode evenSet xOffset node =
    case node.value of
        Just value ->
            viewFilledNode evenSet xOffset node value

        Nothing ->
            viewEmptyNode xOffset node


{-| A real node: a solid circle (orange if highlighted as even, blue
    otherwise) with its value written inside.
-}
viewFilledNode : List Int -> Float -> PositionedNode -> Int -> Svg Msg
viewFilledNode evenSet xOffset node value =
    let
        cx =
            String.fromFloat (node.x + xOffset)

        cy =
            String.fromFloat (node.y + 40)

        fillColor =
            if List.member value evenSet then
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
            , SvgAttr.fontSize "12"
            ]
            [ Svg.text (String.fromInt value) ]
        ]


{-| An empty child slot: a dashed, unfilled circle, so students can see
    exactly where a new value would be inserted.
-}
viewEmptyNode : Float -> PositionedNode -> Svg Msg
viewEmptyNode xOffset node =
    circle
        [ SvgAttr.cx (String.fromFloat (node.x + xOffset))
        , SvgAttr.cy (String.fromFloat (node.y + 40))
        , SvgAttr.r (String.fromFloat nodeRadius)
        , SvgAttr.fill "white"
        , SvgAttr.stroke "darkgray"
        , SvgAttr.strokeWidth "2"
        , SvgAttr.strokeDasharray "5,5"
        ]
        []



-- MAIN -----------------------------------------------------------------------


main : Program () Model Msg
main =
    Browser.sandbox
        { init = init
        , update = update
        , view = view
        }