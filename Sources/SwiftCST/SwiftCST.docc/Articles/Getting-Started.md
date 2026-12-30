# Getting Started

Add SwiftCST to a package, read a table, and move your text into files.

## Overview

You need Swift 6.3 or later.

### Add the package

Add SwiftCST to your dependencies, and its product to your target, in `Package.swift`:

```swift
// swift-tools-version: 6.3
import PackageDescription

let package = Package(
    name: "PostOffice",
    dependencies: [
        .package(url: "https://github.com/tonytins/swift-cst", from: "0.5.0"),
    ],
    targets: [
        .executableTarget(
            name: "PostOffice",
            dependencies: [.product(name: "SwiftCST", package: "swift-cst")]
        ),
    ]
)
```

### Read a table

A CST document is a table of values. Each value sits between two carets, with its key before it.
This is a whole program that reads one:

@Snippet(path: "GettingStarted", slice: "whole")

- ``CSTTable/init(_:)`` reads the document once. It never fails: anything malformed is listed in
  ``CSTTable/problems``, and the rest of the table still works.
- ``CSTTable/value(forKey:)`` finds a value, or returns `nil` if there isn't one. A key has to match
  whole, so `mail` doesn't find `mail box`.
- ``CST/format(_:with:)`` fills placeholders such as `%d` and `%s`, in order. Values keep theirs until
  you ask, since some tables hold data that only looks like text.

### Move your text into files

Text is easier to edit and translate outside your code. Make a folder named `Text` beside
`Package.swift`, and save this in it as `_1_post office.cst`:

```
title ^Post Office^
mail ^You have %d new messages.^
```

The `1` in the file's name is the table's ID, and the rest is for people. ``UIText`` finds the table by
that ID:

@Snippet(path: "TextFolder", slice: "whole")

`Text` is looked for in the folder the program is run from, which is the package's when you use
`swift run`.

### Where to go next

- <doc:/tutorials/SwiftCST> builds a small program in two languages, a step at a time.
- <doc:Writing-CST-Files> has everything a table can hold, for whoever writes the text.
- <doc:Filling-Placeholders> lines numbers up, and covers what happens when variables don't match.
- <doc:When-a-Table-Has-Mistakes> helps you find a missing caret.
- <doc:Loading-The-Sims-Onlines-Text> reads an install, or a folder for each language.
- <doc:Layering-Folders> lays a mod's tables over a game's.
