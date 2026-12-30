# 🔠 SwiftCST

SwiftCST is a library for parsing Maxis' key-value pair format. It can be used with custom frameworks or the original `UIText` APIs.

## What is CST?

Caret-Separated Text (or CST) is a string-text format: a plain-text resource format with digits or words as keys and each value enclosed between carets. (e.g. `<key> ^<value>^`) Maxis used it as early as Sims Steering Committee, a prototype of The Sims, for animation, file, and texture names, and later in The Sims Online for its interface text. It's handy on its own for any project that wants a simple table of strings or a clear path to translation.

## Features

- [x] TSO compatible, checked against the beta, base game, and New & Improved
    - [x] Values with no key, and names above values
    - [x] Keys with spaces, and indented keys
    - [x] Variables
    - [x] UTF-8 and Windows-1252 files
    - [x] References between tables
- [x] Sims Steering Committee compatible
    - [x] Numbered keys such as `1.label` and `1:`
    - [x] `.dir` folders of `#<id>#<name>.cst` tables, laid over one another
- [x] Multiline values
- [x] C-style comments
- [x] Malformed entries reported rather than stopping the read
- [x] UIText

The format is described in [the CST specification](doc/CST.md).

## Editor Support

Syntax highlighting for `.cst` files is available for [VS Code](addons/vscode/README.md) and
[Zed](addons/zed/README.md), loaded from this repository. The
[Tree-sitter grammar](addons/tree-sitter-cst/README.md) behind the Zed extension works in other
editors that use Tree-sitter too.

## Installation

```swift
let package = Package(
    // name, platforms, products, etc.
    dependencies: [
        // other dependencies
        .package(url: "https://github.com/tonytins/swift-cst.git", from: "0.5.0"),
    ],
    targets: [
        .executableTarget(name: "<your-game>", dependencies: [
            // other dependencies
            .product(name: "SwiftCST", package: "swift-cst"),
        ]),
        // other targets
    ]
)
```

Or in Xcode: File -> Add Package Dependencies, then paste the repo URL.

## Usage

```swift
import SwiftCST

let table = CSTTable(
  """
  // The post office's text.
  title ^Post Office^
  mail ^You have %d new messages.^
  """)

if let title = table.value(forKey: "title") {
  print(title)  // Prints: Post Office
}

if let mail = table.value(forKey: "mail") {
  print(CST.format(mail, with: [5]))  // Prints: You have 5 new messages.
}

print(table.value(forKey: "parcels") ?? "No parcels")  // Prints: No parcels
```

A missing key is `nil`, a malformed entry is listed in `table.problems`, and the rest of the table still
works.

`UIText` reads tables from files, laid out as The Sims Online's are, and `CSTLayers` lays one folder of
tables over another.

## Documentation

- [Getting started](https://tonytins.github.io/swift-cst/documentation/swiftcst/getting-started)
- [Open a post office](https://tonytins.github.io/swift-cst/tutorials/swiftcst), a tutorial
- [Writing CST files](https://tonytins.github.io/swift-cst/documentation/swiftcst/writing-cst-files), for whoever writes or translates the text
- [Filling placeholders](https://tonytins.github.io/swift-cst/documentation/swiftcst/filling-placeholders)
- [When a table has mistakes](https://tonytins.github.io/swift-cst/documentation/swiftcst/when-a-table-has-mistakes)
- [Loading The Sims Online's text](https://tonytins.github.io/swift-cst/documentation/swiftcst/loading-the-sims-onlines-text)
- [Layering folders](https://tonytins.github.io/swift-cst/documentation/swiftcst/layering-folders), such as a mod's over a game's

The [documentation site](https://tonytins.github.io/swift-cst/documentation/swiftcst/) also has every type.

The program the tutorial makes is finished in [`Example`](Example):

```sh
cd Example
swift run PostOffice french
```

## Supported Versions

| swift-cst    | Minimum Swift Version |
| ------- | --------------------- |
| ``0.1.0 ...`` | 6.3                   |

## License

I license this project under BSD-3-Clause license — see the [LICENSE](LICENSE) file for full text.
