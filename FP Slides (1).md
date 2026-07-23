---
width: 1920
height: 1080
theme: dracula
notesSeparator: "_note:"
transition: fade
mermaid:
  themeVariables:
    fontSize: 26px
  theme: dark
  look: handDrawn
  darkMode: true
slideNumber: "true"
showSlideNumber: all
---
# Functional Programming
## Yusuf M Motara
#### 2026 Edition

---

## Administration
📋️ means “assessed”

- 5 weeks
- 5 practicals
	- Practical work (2¼ hours)
	- 📋️ Practical test (30 minutes)
- 📋️ 5 tests (every Friday, in class-time)
	- Except for the last test,
```mermaid
flowchart LR
id1([Test Fri])
id2([Collect Mon])
id3([Corrections Tues])
id4([Collect Wed])
id1 --> id2
id2 --> id3
id3 --> id4
```
- Office hours: book a slot, Mon-Fri, unless I have another meeting
	- Show me your conversation with AI, or I won't help you

---
## Expectations
- Please be on time
- No distractions (cellphone, earbuds, etc)—they will mess with your learning; it's only 45 minutes of your 24-hour day
- Attend lectures.  The *content* is in the slides, but the *explanation* is in the lectures.
	- You will be tested on both, leaning towards explanation/comprehension
- [Office hours](https://calendar.app.google/DNGnECeaLfgxwyPt7): book a slot 8h in advance
- Take notes, so that you do not forget important information
- You will learn things from the demos that aren't on the slides
- I expect you to use AI **and** learn to interpret/modify/design functional code
- I will lie to you to simplify things (practical side) and then lie less to you (theory side)

Let's negotiate.

---

## The World You Used To Have

```mermaid
flowchart LR
id1([System])
id2([Code])
id3([Design])
id4([Understanding])
id1 -- of --> id2
id2 -- has --> id3
id3 -- due to --> id4
```

- Understanding is needed because
	- _if something must be made_, somebody needs to create it; and
	- _if something goes wrong_, somebody has to fix it; and
	- _if something works_, somebody will probably be asked to extend it.

You can't do any of this _properly_ without understanding what you're doing.

- The “gold standard” used to be “assess the code”
- Code was a proxy for Understanding and Design ability
- Write enough code, and you could put it all together into a System

This world is now gone.

_note: I see no need to assess you on, or teach you, skills that are largely unnecessary

---

## The World You Now Have
```mermaid
flowchart LR
id1([System])
id2([Code])
id3([Design])
id4([Understanding])
id1 -- of --> id2
id2 -- has --> id3
id3 -- due to --> id4
```
### AI's job
- Create the initial system
- Write _most_ of the code for the system

AI is typically much faster than you
### Your job
1. **Identify** and **discuss** design problems and design alternatives
	- Requires Design ability
2. **Review** AI's work for correctness and completeness
	- Requires Understanding
3. Create **tests** to verify correctness and eliminate regressions
4. **Manually correct** and **develop** code when the AI can't get it right
	- Requires Code

---

## Useful tools
- [DeepSeek](https://chat.deepseek.com) to work through confusion (switch on DeepThink _and read it_)
- [GLM](https://chat.z.ai) to work through code
- [Ellie](https://ellie-app.com) for writing small code
- VS Codium + ecosystem tools for big code:
	- git (obviously)
	- nodejs (to install other tools)
	- elm compiler `elm` (already on lab machines), formatter `elm-format`, test framework `elm-test`, hot-reloader + debugger `elm-watch`
		- `npm install -g elm elm-format elm-test elm-watch`

Use DeepSeek for concepts, GLM for code, Ellie for experiments

---

## What will be REALLY important?
+ 🌟 **Faith** 🌟
	+ If you do not **believe** that I am telling you the **truth**, you will never grasp what I say
- Practice
- Theory
- Interact with your AI
- _Discuss_ with your AI (and me!!)

---

# Overview

---
## What is Functional Programming?
Briefly, Functional Programming is “programming with immutability”
- In “normal” programming, you have _values_ that are _mutable_ (i.e. they can **change** after they have been created)

```python
d = [4, 5, 6]
d[1] = 99
print(d) # prints [4, 99, 6]: middle element has been CHANGED
```

- In functional programming, all values are _immutable_ (i.e. they **cannot change** after they have been created)
	- Solution: generate and return a _new value_ every time that you feel the need to “change” something
- You can think of a _function_, conceptually, as a _parameterised value_, e.g. $f(x) = x^2 + \frac{x}{2} + 1$
	- In fact, a function in a functional language **is a value**

> [!tip] In an imperative language, you are like a chef modifying a dish
> In a functional language, you are like a trainer evolving a Pokémon

---

## Consequences of Immutability
Values cannot change after they have been created

- The only way to proceed in a computation is by _generating new values_
- “Statements”—which do not generate a value—are **useless**; only _expressions_ are valuable
- You _cannot change_ any value (they are all immutable), nor can you _change the environment_ (also immutable)
- **Deterministic** functions: A function $f$ will always return the _same result_ when given the _same parameters_, _without_ relying on anything other than those parameters to generate its input
- **No side-effects**: there are no _externally-visible_ changes that a function makes, apart from generating a result
- **Pure functions**: functions are deterministic and have no side-effects
- **Referential Transparency**: a symbol can be replaced by its value at any point, or vice versa, without altering the meaning of the computation

---

## Typed Functional Programming
In this course, we will study _typed_ functional programming

This means that _every value_ has a _type_

**Top-level** values must have **explicit** types; nested values typically have **inferred** types

We handle types first because they are the foundation on which the rest of the language is built

> [!tip] AI _loves_ types!—entire classes of errors are prevented, root causes become more obvious, and the error messages shown tend to be much clearer and richer

We will use Elm as our language of instruction.  Features of Elm are:
1. Whitespace is significant
2. Nesting shows scope

---
## The Elm Architecture
![[elm-architecture-slides-edition 3.svg|950]]
- Core loop: view ↔️ update
- _Pure computation_ on the “Elm Application” side
_note: open a browser and show the basic Ellie example (counter) here

---

# Elm Basics: Part 1 of 2
## Types

---

## Basic Elm types
- `Float` (get it with `toFloat : Int -> Float`)
- `Int` (get it with `toInt : Float -> Int`)
- `Bool`
- `String` (join strings with `++`)
	- Use `String.fromInt` or `String.fromFloat`
	- Use `String.toInt` or `String.toFloat`
- `Char`
- `()` (this is called “unit”, and yes, it is an actual type)

Each has its own **cardinality** (number of distinct representable values)

Each can be **matched** by a **pattern** using a **name** to which it will be **bound**

(**Binding**: a _referentially transparent_ link between a _symbol_ and an _immutable value_ within a _scope_)

---

## Built-in Parametrically Polymorphic Elm Types
“Parametrically Polymorphic” means that the type is **universally quantified** ($\forall$) over some other type(s): the $a$, $b$ etc are **type parameters**

- `List` $a$
	- A list literal: `[6, 3, 8]` is a `List Int`
	- **Cons** an element to the start of a list with `::`, returning a new list
	- Join lists with `++`, returning a new list
	- Extract data with list-literal patterns or cons-patterns
	- Lists are, internally, singly-linked lists; use them accordingly
- `Maybe` $a$
	- An **optional** literal: `Just 5` or `Nothing`
- `Result` $e$ $v$
	- A `Result String Float` literal: `Ok 8.3` or `Err "Name was blank"`
- We use `Maybe` $a$ and `Result` $e$ $v$  instead of exceptions

Other types are available via imports (e.g. `import Dict` or `import Set`)

More than one type name together (e.g. `List Int` or `Html Msg`) _always_ means you're dealing with a parametrically polymorphic type 

---

## Custom types: Product Types (1 of 2)

**Tuples** and **records** are **product types**: the number of unique representable values (**cardinality**) of a product type can be obtained by _multiplying_ the cardinalities of the component types

Tuples are an _unnamed_ group of types; records are a _named_ group of types

|                          | **Record**                          | **Tuple**          |
| ------------------------ | ----------------------------------- | ------------------ |
| **Type**                 | `{ x : Int, y : Int, flat : Bool }` | `(Int, Int, Bool)` |
| **Create**               | `{ x = 5, flat = False, y = 9 }`    | `(8, 4, True)`     |
| **Deconstruct**          | `{x, flat}`                         | `(a, b, c)`        |
| **“Update” `k`**         | `{ k \| flat = True }`              | impossible         |
| **Per-field access `k`** | `k.flat`                            | impossible         |

Note: record “update” _creates a **new** record_

---

## Custom types: Product Types (2 of 2)

Product types are often linked to a **type alias** to make them easier to maintain, e.g.
```elm
type alias Coordinate =
  { x : Int
  , y : Int
  , flat : Bool
  }
``` 

A type alias is a name that _expands_ to the actual type

- Tuples are compared via **structural comparison**; order of fields matters for tuples
- Field names must start with a lowercase letter
- Type alias names must start with an uppercase letter
- In Elm, the maximum number of values in a tuple is *3*
- Fields can be accessed via a special function-name for each field, e.g. `.x : Coordinate -> Int` and `.flat : Coordinate -> Bool`
- If you make a type alias for a _record_, Elm also creates a “constructor” function with the type alias name, e.g. `Coordinate : Int -> Int -> Bool`

Product types are not considered as new types in Elm; they are just groups of existing types whose cardinality is already known

_note: show these in Ellie

---

## Custom types: Sum Types

The cardinality of a **sum type** is calculated by **adding** the cardinalities of their component types

Sum types are sometimes called **tagged unions** because there is a **constructor** (a unique “tag”) linked to each case

Given
```elm
type Shape
  = Circle Int -- radius
  | Rectangle Int Int -- width and height
  | Square Int
  | Point
```
cardinality is $|Int| + (|Int| \times |Int|) + |Int| + 1$ and you can construct a sum type by using its constructor name and giving it the values it needs, e.g. `Rectangle 8 10` or `Point`

- Type names and constructor names must start with a capital letter
- You can **match** data inside a sum type and **bind** it to a name by using a **tagged union pattern**

Sum types are considered to be new types with original cardinality and values, so we say `type` rather than `type alias`

---

## Custom types: Exponential Types
The cardinality of an exponential type $A \to B$ is $|B|^{|A|}$

All functions are exponential types; and therefore,

$A \to B \to C$ has cardinality $(|C|^{|B|})^{|A|} = |C|^{(|B| \times |A|)}$

> [!tip] Ask yourself: how many _different functions_ can be written which map $A \to B$?

Interestingly, this is the same as the cardinality of $(A, B) \to C$

---
## Recursive and polymorphic types

These are possible
```elm
type Tree a
  = Empty
  | Node (Tree a) a (Tree a)
```
…but unless you are writing a _very general program_ (e.g. a data-structure library), you are probably making a mistake by making your data structures polymorphic

A list is typically defined as
```elm
type List a
  = EmptyList
  | Cons a (List a)
```

Later on, you will see how we naturally use recursive code to work with recursive types

---
# Elm Basics: Part 2 of 2
## Selection, Functions, Iteration

---

## General form of an expression
```elm
let
  pattern1 =
    body1
  pattern2 =
    body2 -- can refer to pattern1
in
  body3
```
- Bodies can be multi-line
- `let`…`in`-part is optional
	- Only useful if you want to bind names
- Each `body` can contains its own nested expressions
- Names must be unique within their scope

At the **top-level** (i.e. “module”-level in Elm), you can bind names as
```elm
name = body
```

---

## Selection (1 of 2)

```elm
if condition then
  result1
else
  result2
```
Features to note:
- This is an _expression_, just like `a + b`; the result of the expression will either be `result1` or `result2`
- The `condition` part _must_ have a `Bool` type
- There _must_ be an `else` branch
- Both branches must have the same type

---

## Selection (2 of 2)

```elm
case value of
  pattern1 ->
    body1
  pattern2 ->
    body2
  …
```
Features to note:
- First pattern to match “wins”; the rest of the bodies are ignored
- Patterns are used to extract data
- _Only_ `case` can select based on the _shape_ of data: `if` cannot do this!
- If the patterns are not **exhaustive**, then the program will not compile
- If patterns are **not reachable**, you will be informed

---

## Functions (Part 1 of 2)
A function looks like
```elm
triangleArea : Float -> Float -> Float
triangleArea base height = 0.5 * base * height
```
and you call (or **apply**) it as
```
triangleArea 3 4 
```
Features to note:
- Functions must begin with a lowercase letter
- Functions are **first-class**: they can be used in any context that a value can be used in… because functions _are_ values
- Parameters are **patterns** separated by space
- Arguments are values separated by space
- Arguments are **bound** from the left; if you provide fewer arguments than a function wants, then the result is a function taking the rest of arguments

---

## Functions (Part 2 of 2)
A function looks like
```elm
triangleArea : Float -> Float -> Float
triangleArea base height = 0.5 * base * height
```
and you call it as
```
triangleArea 3 4 
```
Features to note:
- The **type** of the function must be indicated on a **top-level** function
- A function without a name (i.e. a **lambda function**) begins with `\`, followed immediately by the first parameter, with the body beginning after `->`
  
  `\c x y -> if c then x else y`
- Functions have access to the **lexical scope** that existed at the time that they were created

---

## Iteration (1 of 2)
Iteration is done via recursion, which must have
1. A **base case** (which returns the final result)
2. A **recursive case** (which calls the function again, to work on a _smaller_ sub-problem)
	- Optional: an **accumulator** parameter/value that builds up something close to the final result that will be returned

(there are also specialised functions to do particular kinds of mapping; we will cover those later)

General form 1:
```elm
myRecursiveFunc : Int -> Int -> Int
myRecursiveFunc a b =
  if b > 0 then
    myRecursiveFunc (a - 1) (b - 1)
  else
    a
```
Here, the `b` is the parameter that determines which case to choose; `a` is the accumulator.  This would probably be called as, e.g., `myRecursiveFunc 0 10` 

---

## Iteration (2 of 2)
Iteration is done via recursion, which must have
1. A **base case** (which returns the final result)
2. A **recursive case** (which calls the function again, to work on a _smaller_ sub-problem)
	- Optional: an **accumulator** parameter/value that builds up something close to the final result that will be returned

(there are also specialised functions to do particular kinds of mapping; we will cover those later)

General form 2 (very often used with **recursive structures**):
```elm
myRecursiveFunc : Int -> List Int -> Int
myRecursiveFunc a b =
  case b of
    [] ->
      a
    h::t ->
      myRecursiveFunc (a + h) t
```
Here, `b` is the parameter which determines which case to choose; `a` is the accumulator.  This would probably be called as, e.g., `myRecursiveFunc 0 [3, 6, 1]`

---

# Theory

---

## Pure computational functions
What is a function, mathematically speaking?

Here is a $\mathbb{N} \to \mathbb{R}$ function: $x \mapsto x^2 + \frac{x}{3} + 1$
- Maps a **domain** to a **codomain**
	- Domain & codomain show _what kind of things_ the input & output are
	- Domain & codomain, together, fully-specify the **type** of the function
- Either **terminates** (provides a correct answer) or does not terminate (loops infinitely / throws an exception)
	- If it always terminates properly, it is a **total function**; otherwise, it is a **partial function**
- Maps each element of the domain to an element of the codomain—and _does nothing else_ (i.e. it is **pure**)
- Function name is not required
- Immutable values are bound to symbols

> [!note] A function, conceptually, can be defined as: **anything** which **accepts** _one_ **input value** and, when given that input, **generates** _one_ **output value**

Values and functions are all you need for computation

---

## Why do we use sum & product types?

1. No runtime exceptions
	- Total functions cannot fail
	- _Well-typed_ functions are total
	- All errors are partial functions in disguise
	- `Maybe` and `Result` types can make a partial function total by _expanding the codomain_
	- Trade-off: caller deals with an expanded codomain
2. Sum types & product types, together, allow you to represent any representable data

---

# Functional Patterns (1 of 2)
## Syntax

---

## Pipelining

**Pipelining** (via the `|>` operator) is a convenient and readable way to pass a value through multiple functions in sequence

**What it does:** Takes the result of the left-hand expression and passes it as the **last** argument to the function on the right.  

**When to use:** When you have a chain of transformations and you want to read them in the order they happen (left‑to‑right).

Without pipelining:
```elm
String.toUpper (String.trim (String.toLower input))
```

With pipelining:
```elm
input |> String.toLower |> String.trim |> String.toUpper
```

---

## Backwards pipe
**Backwards piping** (via the `<|` operator) is used when it is more readable than brackets

**What it does:** Takes the result of the right‑hand expression and passes it as the **only** argument to the function on the left. (It is essentially `|>` flipped)

**When to use:** When you want to write `f (g x)` as `f <| g x` to remove brackets.

Without backwards piping:
```elm
String.fromInt (List.length [1,2,3])
```

With backwards piping:
```elm
String.fromInt <| List.length [1,2,3]
```

---

## Composition

**Composition** is a way of taking two functions, $f$ and $g$, and expressing $g \circ f$ \
via the syntax `f >> g`

**What it does:** Creates a new function that applies the left‑hand function **first**, then the right‑hand function. In other words, `(f >> g) x = g (f x)`

**When to use:** When you want to build a pipeline as a single function, _without_ applying it immediately

Example:
```elm
cleanAndUppercase : String -> String
cleanAndUppercase = String.trim >> String.toUpper
```

---

## Backwards composition

**Backwards composition** is a way of taking two functions, $f$ and $g$, and expressing $f \circ g$ \
via the syntax `f << g`

**What it does:** Creates a new function that applies the right‑hand function **first**, then the left‑hand function. In other words, `(f << g) x = f (g x)`

**When to use:** When you want to express the composition in the same order as mathematical notation $f \circ g$

Example:
```elm
trimAndLower : String -> String
trimAndLower = String.toLower << String.trim  -- executes trim first
```

---

# Functional Patterns (2 of 2)
## Techniques

---
## Closures
A function's **arity** is the number of “input slots” that must be supplied before the result is a non-function value

- Supplying an input to function _decreases_ its arity by increasing the number of **bound** symbols and decreasing the number of **free** symbols in the function
- The minimum arity of a function is 1 (because a 0-arity function is impossible)
- A function has access to the lexical scope in which it was created
- A **closure** is a function value with one or more **bound** symbols
- Closures are used to
	- delay execution, and
	- carry a lexical scope, and
	- hide a lexical scope

_note: why carry a lexical scope? Because then you can e.g. do most of an expensive computation, and use your function as a lookup table

---
## Curried functions
If function $f$ returns a function $g$, then $f$ is called a **curried function**

- Remember that conceptually, _all_ functions accept only _one_ input and generate only _one_ output
- We are able to _simulate_ multiple-input functions because all functions in a functional language are **curried**: they accept one input, and then return a function with a decreased **arity**, until the arity reaches 0

---

## Higher-order functions
A function that **accepts** or **returns** a function is called a **higher-order function**

- A function $f$ which _accepts_ a function $g$ as a parameter will typically use $g$ to **specialize** its functionality
- When a function _returns_ a function $h$, then $h$ is typically used as a closure

---
## Partial application
When we specify a **part** of a function's inputs, and leave the rest of them to be specified later, then we say that the function has been **partially applied**

- We often do this to _partially_ specialize a function
- Partial functions always higher-order functions because they always return a closure
- A partially applied function has a reduced **arity**

> [!danger] Not to be confused with a **partial function**

---

## Tail recursion
Tail recursion does not affect the meaning of a computation, but affects how it is executed

It is used to avoid “blowing up” the stack via too many recursive calls

- A **recursive call** is in **tail position** if _nothing_ needs to be done _after_ the recursive call
- A **recursive function** is **tail-recursive** if all recursive calls are in tail position

Tail recursion allows the runtime to _reuse_ the _same stack frame_ rather than creating any new stack frames

---

## Classifying functions
It is useful to look at a function and understand its classification, in terms of what has been covered.  This will often give you clues about its use, intended purpose, and limitations.

A function can have *many classifications* at the same time.  For example, a function might be a tail-recursive total closure.

---

# Functional System Design

---

## Overall system design
![[elm-architecture-slides-edition 3.svg|900]]
Notice that:
1. The Elm runtime ensures that _only valid values_ are ever seen by the system
2. The “view” describes HTML as a data-structure only
3. The runtime handles input and output
4. The application itself is 100% pure computation: zero side-effects, total determinism

This _isolation_ of side-effects and non-determinism is a common way to build functional systems with strong guarantees, e.g. “Elm applications cannot fail at runtime”

---

# “Standard” Functional Programming Functions

---

## Why use these functions?
- Write less code
- Be able to reason clearly about the code
- Use common abstractions
- Typically available across functional languages (and many have even made their way into _non_-functional languages!)


---
## Identity
`a -> a`

**What it does:** Returns its argument unchanged.  

**When to use:** Rarely needed directly, but useful as a placeholder (e.g., default transformation) or when a function expects a function and you don’t want to change anything

```elm
identity 42        -- 42
List.map identity [1,2,3]  -- [1,2,3] (does nothing)
```

---

## Maybe.map
`(a -> b) -> Maybe a -> Maybe b`

**What it does:** Transforms the value inside a `Maybe` if it is `Just`, otherwise returns `Nothing`

**When to use:** When you have an optional value and you want to apply a function which _doesn't know about optional values_  
```elm
Maybe.map (\x -> x * 2) (Just 5)   -- Just 10
Maybe.map (\x -> x * 2) Nothing    -- Nothing
```

---
## Maybe.andThen
`(a -> Maybe b) -> Maybe a -> Maybe b` \
(called **bind** in most functional languages)

**What it does:** Chains `Maybe`‑producing functions; if the first returns `Nothing`, the chain stops

**When to use:** When you need to perform several operations that may each fail, and you want to stop early
```elm
parsePrefixedNum : String -> Maybe Int
parsePrefixedNum s =
  String.uncons
  >> Maybe.andThen (\(_, n) -> String.toInt n)
```

---

## Maybe.withDefault
`a -> Maybe a -> a`

**What it does:** Extracts the value from a `Just`, or returns a default if `Nothing`

**When to use:** When you have a fallback value and you’re ready to handle the absence
```elm
Maybe.withDefault 0 (Just 5)   -- 5
Maybe.withDefault 0 Nothing    -- 0
```

---
## Filter
`(a -> Bool) -> List a -> List a`

**What it does:** Keeps only elements that satisfy a predicate (returns a new list)

**When to use:** When you need to remove elements based on a condition

```elm
List.filter (\x -> x > 0) [-1,2,-3,4]  -- [2,4]
```


---

## All, Any
`(a -> Bool) -> List a -> Bool`

**What it does:** Returns `True` if all/any elements satisfy the predicate

**When to use:** To check a universal ($\forall$) / existential ($\exists$) condition over a list (e.g., all/any numbers are even)

```elm
List.all (\x -> x > 0) [1,2,3]   -- True
List.all (\x -> x > 0) [1,-2,3]  -- False
List.any (\x -> x < 0) [1,2,3]   -- False
List.any (\x -> x < 0) [1,-2,3]  -- True
```

---
## Map
`(a -> b) -> List a -> List b`

**What it does:** Applies a function to every element, returning a new list of the same length

**When to use:** When you want to transform every element uniformly

```elm
List.map (\x -> x * x) [1,2,3,4]  -- [1,4,9,16]
```

---

## IndexedMap
`(Int -> a -> b) -> List a -> List b`

**What it does:** Applies a function to every element along with its index, returning a new list of the same length

**When to use:** When you want to transform every element uniformly and take its list position into account

```elm
List.indexedMap (\i x -> (i,x)) [10,20,30,40]  -- [(0,10), (1,20), (2,30), (3,40)]
```


---

## ConcatMap
`(a -> List b) -> List a -> List b` \
(called **flatMap** in most functional languages)

**What it does:** Applies a list-returning function to each element, then flattens the result into one list

**When to use:** When each element maps to multiple outputs

```elm
List.concatMap (\n -> List.repeat n n) [1,2,3]
-- [1,2,2,3,3,3]
```

---

## FilterMap
`(a -> Maybe b) -> List a -> List b` \
(called different names (**choose**, **mapMaybe**, **collect**, etc) in other functional languages)

**What it does:** Combines `filter` and `map` in one pass: apply a function that returns `Maybe`, keep only `Just` results

**When to use:** When you want to transform and discard failures simultaneously

```elm
List.filterMap String.toInt ["1","2","bad","3"]  -- [1,2,3]
```

---

## Foldl, Foldr
`(a -> b -> b) -> b -> List a -> b`

**What it does:** Reduces a list to a single value, processing **l**eft‑to‑right / **r**ight-to-left

**When to use:** To accumulate a result (e.g., sum, product, building a reversed list).

```elm
List.foldl (+) 0 [1,2,3,4]   -- 10
List.foldl (::) [] [1,2,3]   -- [3,2,1] (reverses)
List.foldr (::) [] [1,2,3]   -- [1,2,3] (preserves order)
List.foldr (+) 0 [1,2,3,4]   -- 10 (same as foldl for associative ops)
```

---

## Length
`List a -> Int`

**What it does:** Returns the number of elements in the list

**When to use:** When you need the size of a list

Note: if you are ever comparing list length to _zero_, strongly consider pattern-matching against `[]` instead

```elm
List.length [1,2,3,4]  -- 4
```

---
## Reverse
`List a -> List a`

**What it does:** Returns a new list with the elements in reverse order

**When to use:** When you need the opposite order (e.g., after building with cons)
```elm
List.reverse [1,2,3,4]  -- [4,3,2,1]
```

---

## Member
`a -> List a -> Bool`

**What it does:** Returns `True` if a given value exists in the list (uses equality)

**When to use:** To check membership in a list

```elm
List.member 3 [1,2,3,4]  -- True
List.member 5 [1,2,3,4]  -- False
```

---

# Testing
## Property-based and Unit

---

## Property-based tests
A property-based test checks that an _invariant property_ holds for _any example_.  It tests via **fuzzing**.
```elm
-- Invariant: reverse is its own inverse
suite : Test
suite =
    describe "List properties"
        [ fuzz (list int) "reversing twice is identity" <|
            \list ->
                list
                |> List.reverse
                |> List.reverse
                |> Expect.equal list
        ]
```

Instead of testing _one_ specific input, a **fuzzer** generates **hundreds of random inputs** and checks that a **property** holds for all of them. This catches edge cases you might never have thought to test manually.

Different built-in fuzzers are in the `Fuzz.*` module

> [!tip] AI code is ideally verified for **all cases**—not just the cases the AI tested based on its prompt
> Fuzzers take more time to run, but are an excellent defence against subtle edge-case bugs introduced by an AI

---

## Unit tests
Unit tests check _specific cases_ to exercise specific paths in the code.  They can often be used to catch **regressions** and **edge-cases**.

- `describe` groups related tests together; can be nested arbitrarily
- `test` defines one specific test case
- `Expect.*` checks that the _tested value_ is the _expected value_
```elm
suite : Test
suite =
    describe "Calculator"
        [ describe "addition"
            [ test "2 + 2 equals 4" <|
                \_ -> Expect.equal 4 (2 + 2)
            , test "3 + 5 equals 8" <|
                \_ -> Expect.equal 8 (3 + 5)
            ]
        , describe "subtraction"
            [ test "5 - 2 equals 3" <|
                \_ -> Expect.equal 3 (5 - 2)
            ]
        ]
```

---

# Functional Design Guidelines

---

1. Start with the right data shapes
2. Prefer `case` to `if`
3. Prefer pattern-matching to manual access
4. The data you are working with goes in pipelining position
5. Prefer composition to pipelining
6. Prefer pipelining to multiple binds
7. Prefer built-in functions to custom functions
8. Prefer lambda functions to short single-caller global functions
9. Prefer local functions to long single-caller global functions
10. Make concrete functions _before_ polymorphic functions: YAGNI
11. Let the caller handle the problem
12. Prefer cons+reverse to joining lists in recursive functions
13. Prefer accumulators and tail recursion internally
14. Get it working, then factor it out
15. Readability counts

---

## 1. Start with the right data shapes
Design your types before writing functions.  Good design makes functions trivial and small to write.
```elm
-- If you need a shape, model it clearly
type Shape
  = Circle Float   -- radius
  | Rectangle Float Float  -- width, height

area : Shape -> Float
area shape =
  case shape of
    Circle r ->
      pi * r * r

    Rectangle w h ->
      w * h
```

---
## 2. Prefer `case` to `if`

`case` allows pattern‑matching on _any_ data structure (sum types, tuples, lists, records), while `if` only works on `Bool` expressions.

Whenever you are branching on more than a simple true/false condition—especially when working with custom types, `Maybe`, `Result`, or multiple cases. `case` forces you to handle all possibilities (exhaustiveness), which eliminates entire classes of bugs.

```elm
-- Brittle & non‑exhaustive if you later add more Shape variants:
describe : Shape -> String
describe shape =
    if shape == Circle 5 then "circle" else "rectangle"

-- Prefer (exhaustive, compiler‑checked, clear):
describe : Shape -> String
describe shape =
    case shape of
        Circle r -> "circle of radius " ++ String.fromFloat r
        Rectangle w h -> "rectangle"
        Square s -> "square"
        Point -> "point"
```

---
## 3. Prefer pattern‑matching to manual access
Avoid using accessor functions; use patterns in function parameters as well as `case` expressions and `let` sections

Pattern-matching checks the shape of data and extracts it, making your code shorter and more readable

Without pattern-matching:
```elm
-- long, logic gets lost in noise
sumTupleList : List (Int, Int) -> Int
sumTupleList list =
  case List.head list of
    Nothing -> 0
    Just h ->
      case List.tail list of
        Nothing ->
          0   -- Shouldn't happen, but we have to handle it
        Just t ->
          Tuple.first h + Tuple.second h + sumTupleList t
```

With pattern-matching
```elm
-- short, clear
sumTupleList : List (Int, Int) -> Int
sumTupleList list =
    case list of
        [] -> 0
        (x, y)::rest -> x + y + sumTupleList rest
```
            
---

## 4. The data you are working with goes in pipelining position
When making your own functions, always put the data structure you are transforming as the **last** argument

This lets you naturally use `|>` syntax and can also make your code shorter since `f (\x -> g x) = f g`
```elm
-- Data (the list) is the FIRST parameter. ❌
filterExpensiveA : List Float -> Float -> List Float
filterExpensiveA prices minPrice =
    List.filter (\p -> p > minPrice) prices

-- Data (the list) is the LAST parameter. ✅
filterExpensiveB : Float -> List Float -> List Float
filterExpensiveB minPrice =
    List.filter (\p -> p > minPrice)
```

Calling:
```elm
  List.sort prices
  |> (\p -> filterExpensiveA p 100.0) -- Data is first, so we need a lambda to shift it to the last spot
  |> List.map (\p -> p * 0.9)
```
vs
```elm
  List.sort prices
  |> filterExpensiveB 100.0
  |> List.map (\p -> p * 0.9)
```

---

## 5. Prefer composition to pipelining
`>>` makes it easier to see and focus on the _transformation_ pipeline, separating it conceptually from the input

This also leads to shorter and clearer code
```elm
cleanAndUppercase : String -> String
cleanAndUppercase = String.trim >> String.toUpper
```

---

## 6. Prefer pipelining to multiple `let` binds
When chaining operations, `|>` is often cleaner than nested `let`‑bindings

There is no need to name data just for the sake of having a name
```elm
-- Prefer:
result = input |> step1 |> step2 |> step3

-- Over:
let
    a = step1 input
    b = step2 a
    c = step3 b
in c
```

---

## 7. Prefer built‑in functions to custom functions
Use `List.map`, `List.filter`, etc., rather than writing your own recursion for common patterns; `List.foldl` is particularly useful for reducing the amount of code that you need to write

You will often see opportunities to apply this guidance _after_ you initially write the code and get it working

The result is much clearer and less error-prone because there are fewer places for bugs to hide
```elm
-- Good:
squareAll = List.map (\x -> x * x)

-- Avoid:
squareAll list =
    case list of
        [] -> []
        h::t -> (h * h) :: squareAll t
```

---

## 8. Prefer lambda functions to short single‑caller global functions
If a short function is used only once as an argument, write it as a lambda

On the other hand, if a function is used two or more times and has a purpose worth naming, then there is no problem with writing a short global function
```elm
-- Good:
List.filter (\x -> x > 0) numbers

-- Bad:
isPositive : Int -> Bool
isPositive x = x > 0
…
List.filter isPositive numbers
```

---

## 9. Prefer local functions to long single‑caller global functions
If a helper is only used inside one function, define it inside that function with `let`

This avoids cluttering your top-level with extra definitions, and makes it clear that the function is tied to a specific (larger) function's context
```elm
process : List Int -> List Int
process list =
  let
    helper x =
      if x > 0 then x * 2 else 0
  in
    List.map helper list
```

---

## 10. Make concrete functions *before* polymorphic functions: YAGNI
Start with specific types; generalise only when you end up with duplicated patterns of code

Start with:
```elm
findMinimum : Tree Int -> Maybe Int
```

If you end up with `findMinimum` and `findMaximum` and `findMatchingString`, make them all call a general function such as
```elm
find : (a -> Bool) -> Tree a -> Maybe a
```

General polymorphic code is much easier to write when there are already concrete examples to draw from

---

## 11. Let the caller handle the problem (1 of 2)
Don't assume you know what the caller wants to do when something goes wrong; if there isn't something _always-correct_ to do, return `Maybe` or `Result` and let the caller decide

Instead of:
```elm
getMiddleName : String -> String
getMiddleName fullName =
  case String.words fullName of
    _::second::_::_ -> second
    _ -> "" -- Bad! Can hide an actual error!
```

Do (using `Maybe`):
```elm
getMiddleNameA : String -> Maybe String
getMiddleNameA fullName =
  case String.words fullName of
    _::second::_::_ -> Just second
    _ -> Nothing
```

---

## 11. Let the caller handle the problem (2 of 2)
Don't assume you know what the caller wants to do when something goes wrong; if there isn't something _always-correct_ to do, return `Maybe` or `Result` and let the caller decide

Instead of:
```elm
getMiddleName : String -> String
getMiddleName fullName =
  case String.words fullName of
    _::second::_::_ -> second
    _ -> "" -- Bad! Can hide an actual error!
```

Do (using `Result`):
```elm
type MiddleNameError
  = NoMiddleName
  | EmptyString
  | TooManyNames Int

getMiddleNameB : String -> Result MiddleNameError String
getMiddleNameB fullName =
    case String.words fullName of
        [] -> Err EmptyString
        [first] -> Err NoMiddleName
        [first, second] -> Err NoMiddleName
        [first, second, third] -> Ok second
        (_::_::_::_::_) as xs -> Err <| TooManyNames (List.length xs - 2)
```

---

## 12. Prefer `cons` + `reverse` to joining lists in recursive functions
Lists are _singly-linked lists_: concatenating lists is $\mathcal{O}(n+m)$; cons is $\mathcal{O}(1)$; reverse is $\mathcal{O}(n)$

This is expensive, $\mathcal{O}(n^2)$:
```elm
buildBad : List Int -> List Int
buildBad list =
  case list of
    [] -> []
    h::t -> buildBad t ++ [h + 1]  -- repeated concatenation
```

This is cheap, $\mathcal{O}(2n)$:
```elm
buildGood : List Int -> List Int
buildGood list =
  let
    go acc remaining =
      case remaining of
        [] -> List.reverse acc
        h::t -> go (h + 1 :: acc) t
  in
    go [] list
```

---

## 13. Prefer accumulators and tail recursion internally
Non-tail-recursive is risky for large lists:
```elm
sumList : List Int -> Int
sumList list =
  case list of
    [] -> 0
    h::t -> h + sumList t
```

Tail-recursive is safe for large lists.  _Maintain the same external type_ and use tail recursion _internally_:
```elm
sumList : List Int -> Int
sumList list =
  let
    sumAcc acc remaining =
      case remaining of
        [] -> acc
        h::t -> sumAcc (acc + h) t
  in
    sumAcc 0 list
```

---

## 14. Get it working, then factor it out
AI can be very good at “getting it working” for specific cases.  The design work of making the code clean is _your_ job; if you ask AI to do it, it will tend to under-correct or over-correct

If the AI writes this:
```elm
squareAndFilterPositive list =
  List.map (\x -> x * x) list
  |> List.filter (\x -> x > 0)
```

You can factor into this via prompt or manually:
```elm
squareAndFilterPositive =
  List.map (\x -> x * x)
  >> List.filter (\x -> x > 0)
```

---

## 15. Readability counts
Use meaningful names, break long pipelines into lines, be consistent in your patterns, and add comments for non‑obvious logic

> [!note] If it isn't _readable_, then you cannot **review** it properly
> Readability is literally correlated to how well you will do your job

Instead of:
```elm
ac : Int -> Int -> String
ac c y =
  if (c - y) < 13 then "Child" else if (c - y) < 20 then "Teenager" else if (c - y) < 65 then "Adult" else "Senior"
```

Write:
```elm
ageCategory : Int -> String
ageCategory currentYear birthYear =
  let
    age = currentYear - birthYear
  in
    if age < 13 then "Child" -- local understanding
    else if age <= 20 then "Teenager" -- note extra year
    else if age < 65 then "Adult"
    else "Senior" -- synonym for retirement age
```

---

# The End

---
