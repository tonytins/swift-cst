# ``SwiftCST``

Read Caret-Separated Text, the string-text format Maxis used for The Sims Online's interface text.

## Overview

Caret-Separated Text, or CST, is a plain-text format with a key before each value and the value
between carets:

```
// Comments start with // or #.
1 ^The quick brown fox jumps over the lazy dog.^
mail ^You have %d new messages.^
```

Maxis used it as early as Sims Steering Committee, a prototype of The Sims, for animation, file,
and texture names, and later in The Sims Online for its interface text. It also works on its own
for any project that wants a simple table of strings.

SwiftCST has two layers:

- **The CST core**, ``CSTTable`` and ``CST``, reads a document from a `String`. It makes no
  assumptions about where files live, so you can build your own loader on it.
- **Loaders** find tables on disk. ``UIText`` loads text the way The Sims Online does, and
  ``CSTDirectory`` and ``CSTLayers`` load folders of tables, as Sims Steering Committee lays them
  out.

Reading a table never fails. A malformed entry, such as a value that's never closed, is reported
in the table's ``CSTTable/problems``, and the rest of the table stays usable. Values come back
untouched until you fill their placeholders with ``CST/format(_:with:)``.

```swift
let table = CSTTable("""
    1 ^The quick brown fox jumps over the lazy dog.^
    mail ^You have %d new messages.^
    """)

if let mail = table.value(forKey: "mail") {
    print(CST.format(mail, with: [5]))  // "You have 5 new messages."
}
```

The [CST specification](https://github.com/tonytins/swift-cst/blob/main/doc/CST.md) describes
how real files behave, including the shapes this library reads and how sure each rule is.

## Topics

### Reading a Document

- ``CSTTable``
- ``CST``

### Loading The Sims Online's Text

- ``UIText``

### Loading Folders of Tables

- ``CSTDirectory``
- ``CSTLayers``
