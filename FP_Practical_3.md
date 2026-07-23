# Practical 3

## Objectives

- Become familiar with the basic tools used in the Elm ecosystem (compiler, HMR, debugger, etc)
- Use product types, sum types, recursive types, and polymorphic types
- Use AI to transform existing code
- Correcting and guiding development that AIs find to be difficult

## Setup

Setup is the same as it was last week, and the week before.

## Practical

For this practical,

- Do not use/install any Elm packages that aren't in the `elm/*` namespace
- Note that you are using Elm 0.19.2, in case the AI asks
- I suggest that you don't use "ports"—learn the basics first—but I won't stop you

1. Open up DeepSeek. Make sure that DeepThink mode is on.
2. Use this prompt to generate your initial code and commit it, following the process that you followed last week for your initial code:

   > Good day. I am a student who is learning functional programming in Elm 0.19.2. I am writing a demonstration of how binary search trees work. Please could you make me a demo that I can interact with and show students how things work as nodes are added and removed from the tree?
   >
   > I already have some practice with manual recursive functions, but I am learning about map and filter and fold and similar built-in functions. I would appreciate it if you commented on your use of these extensively so that I can understand what they do as I see them used in the code.
   >
   > Only import the functions that you need from libraries. Please indicate whether you understand the scope of this, and ask questions if you are unclear about any aspect.

3. You may have to install additional packages in the `elm/*` namespace. To install `elm/svg` (for example) you would use the command `elm install elm/svg` and follow the prompts.
4. Now you have a baseline system, probably ≈400 lines long, to work with, and your changes are committed. Ensure that you understand every line: if you do not, then you will not be able to tell when the AI is making a mistake, and you will not be able to comment on the design. Note, especially,
   - The use of `List.map`, `List.filter`, and/or `List.fold`;
   - The way in which a recursive structure (the tree) is naturally traversed by recursive functions, including display-related functions;
   - The way in which the Svg package is used, and how a SVG element is rendered by the browser.

I suggest that you work in groups, bringing together your understanding and discussing with each other, to understand all of these things quickly.

## Refactoring

Perform all refactoring in feature branches, for your own sake and sanity.

1. Refactor your view-related functions so that they are small and simple and easy for you to understand.
2. Show empty nodes as dashed circles.
3. What is the maximum height of your tree before it disappears from the screen horizontally? Try to ensure that your tree can show a tree with a height of at least 8, without overlapping.

You are free to work with other class members. Currently, AIs (in general) are not great at visual tree layout so you will probably have to do a lot of thinking and discussing with others.

## Test

Your practical test will assess:

- Traversal and knowledge of a recursive structure
- Knowledge of patterns, syntax and functional techniques
- Ability to identify semantic and/or syntactic errors in a recursive function
- Ability to critique a design (code and/or data structures)
- Ability to read and review polymorphic types and functions

Ellie will be available for you to use during the test.
