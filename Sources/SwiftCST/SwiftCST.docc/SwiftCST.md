# ``SwiftCST``

Keep your program's text in plain files, in the format Maxis used for The Sims Online.

@Metadata {
    @PageImage(purpose: card, source: "lookup", alt: "A table of text, and one line of it filled in and shown by a program.")
}

## Overview

Caret-Separated Text, or CST, is a plain-text table of strings. Each value sits between two carets,
with its key before it. Maxis used it as early as Sims Steering Committee, a prototype of The Sims,
and later for The Sims Online's interface text. SwiftCST reads those games' tables, and yours.

![A table with title, mail, and stamps entries. A program asks for mail with the number 5, and gets "You have 5 new messages."](lookup)

- **New to SwiftCST?** <doc:Getting-Started> goes from adding the package to text in its own files.
- **Reading The Sims Online's tables?** ``UIText`` finds them in an install and looks up their text.
- **Laying folders of tables over each other?** ``CSTLayers`` does it, for Sims Steering Committee's
  tables or for mods.
- **Writing your own loader?** Build it on ``CSTTable``, which reads a document from a `String`.

### What it does for you

- **A mistake costs one entry, not the table.** A value that's never closed is reported in
  ``CSTTable/problems``, and everything after it still reads.
- **It never guesses.** Keys match whole, and a missing one is `nil`, never another entry's text.
- **Values come back as written.** Placeholders stay until you fill them with
  ``CST/format(_:with:)``.
- **It's checked against the real games.** The
  [CST specification](https://github.com/tonytins/swift-cst/blob/main/doc/CST.md) says how their
  files behave, and how sure each rule is.

### Two layers

``CSTTable`` and ``CST`` read a document, and know nothing about files. ``UIText``, ``CSTDirectory``,
and ``CSTLayers`` find tables on disk, and are built on the first two. Use whichever layer suits your
program.

## Topics

### Start Here

- <doc:Getting-Started>

### Reading a Document

- ``CSTTable``
- ``CST``

### Loading The Sims Online's Text

- ``UIText``

### Loading Folders of Tables

- ``CSTDirectory``
- ``CSTLayers``
