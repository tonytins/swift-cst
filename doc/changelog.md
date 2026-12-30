# Change Log

## 0.5.0

SwiftCST has a tutorial and guides, and highlighting for `.cst` files in Zed. An enormous placeholder
width no longer crashes a program.

Changes that can affect existing code:

- The `async` versions of `CST.parse` and `UIText.text`, deprecated since they never waited for
  anything, are gone. Calls with `await` still compile, and Swift warns that the `await` isn't needed.
- `UIText` now finds a table whose file name has zeros before its ID, such as `_0101_strings.cst` for
  table 101, as `CSTDirectory` already did. If a folder has that and `_101_strings.cst`, it now
  reads the first by name, `_0101_strings.cst`. `UIText` still skips `#101#strings.cst`.
- A number placeholder wider than 4,095 stays as written, and the placeholders after it still get
  their own variables. Before, a width such as `%9223372036854775807d` crashed the program, and one
  too long for an `Int` was ignored and the number filled in.

Added:

- The [documentation](https://tonytins.github.io/swift-cst/documentation/swiftcst/) has a new landing
  page, a tutorial, and guides, which replace the usage notes in `doc/README.md`. CI compiles and
  runs the code they show. The tutorial's finished program is in [`Example`](../Example).
- The repository now has a [Zed extension](../addons/zed/README.md) for `.cst` files, with
  highlighting and an outline, and the [Tree-sitter grammar](../addons/tree-sitter-cst/README.md)
  it uses.

Fixed:

- The VS Code extension now highlights keys with spaces, numbered keys and their labels, and every
  placeholder SwiftCST fills. A value that's never closed no longer recolours the entries after it,
  and typing a caret closes it.

## 0.4.1

SwiftCST's API documentation is now published online, and every public symbol's
documentation is rewritten for Swift-DocC. Lookups behave as they did in 0.4.0.

- API documentation is published at
  [tonytins.github.io/swift-cst](https://tonytins.github.io/swift-cst/documentation/swiftcst/),
  with a landing page that groups the types by what they're for.
- The Swift-DocC plugin dependency now uses its current
  `https://github.com/swiftlang/swift-docc-plugin` URL. A package that names that URL
  alongside SwiftCST no longer gets a conflict between the two addresses.
- `UIText.language` was documented as holding a name such as `english.dir`. It holds
  `english`, as it always has, and the documentation now says so.

## 0.4.0

SwiftCST now reads the tables of Sims Steering Committee, a prototype of The Sims
and the earliest known use of CST, and [the CST specification](CST.md) is reworked as a Draft
around that history.

Changes that can affect existing code:

- A number followed by a period or colon is read as a numbered key, as Sims Steering
  Committee writes them. `1.new house window name` on the line above a value gives it the
  key `1` and the name `new house window name`, `5.` gives the key `5`, and `1:^biped^`
  gives the key `1`. Before, `1:` was the whole key and the others were names, so lookups
  for `1:`, `5.`, or the whole `1.new house window name` line now miss. A digit right after
  the separator, as in `1.5` or `10:30`, still leaves the text whole.

No line in the beta, base game, or New & Improved has this shape, so lookups in The Sims
Online's tables are unchanged.

Added:

- `CSTDirectory`, which reads every table in a folder at once, named `#<id>#<name>.cst`
  as Sims Steering Committee writes them or `_<id>_<name>.cst`, and reports any table ID
  used by more than one file
- `CSTLayers`, which looks a table's value up by key or position through several
  directories in order, such as a person's tables over the global ones. An empty value
  moves on to the next layer only when asked with `treatingEmptyAsMissing: true`.

## 0.3.2

Added:

- `UIText(directory:)`, which reads tables kept directly in a directory, such as a game's
  own `uitext` folder, with no language directory. Like `UIText(gameData:language:)`, it
  searches only that directory, not the app bundle.

## 0.3.1

Added:

- `UIText.textIfPresent(for:key:with:)`, which takes its variables as an array, for a
  wrapper that already holds them in one. A variadic parameter can't take an array, and
  passing one to `textIfPresent(for:key:variables:)` fills the first placeholder with the
  whole array's text, so this has its own label.

## 0.3.0

Added:

- `UIText.textIfPresent(for:key:variables:)`, which finds the same text as
  `text(for:key:variables:)` but returns `nil` rather than `*** MISSING ***` when the
  table or key is missing, the value was never closed, or a reference can't be followed
- `UIText(gameData:language:)`, which reads an install's `gamedata` directory in either
  layout: New & Improved's `uitext/<language>.dir`, or the earlier `uitext.dir`

Nothing existing changes. Across the beta, base game, and New & Improved, `textIfPresent`
returns the same text as Hudini's `CSTCatalog` for every key, every miss probed, and every
string the game's `.uis` files use.

## 0.2.0

SwiftCST can now read real The Sims Online tables. The reader was rewritten against the
files from three versions of the game, and [the CST specification](CST.md) is now part of
this project.

Changes that can affect existing code:

- Keys must match whole, so `ok` no longer finds `ok button`. These lookups now return
  `*** MISSING ***`.
- `%%` becomes one `%`, even with no variables.
- `%3d` pads with spaces rather than zeros, as C's `printf` does. `%03d` and `%.3d` still
  pad with zeros.
- A negative number keeps its sign in front when padded, so `%03d` gives `-05` rather than
  `0-5`.
- `UIText` reads each table once, so changes to a file after its first lookup aren't seen.
- `UIText` no longer throws on non-UTF-8 files.

Added:

- `CSTTable`, which reads a document once and gives its values in file order, lookups that
  return `nil` when a key is missing, and a list of problems found
- `CST.format(_:with:)`, which fills a value's placeholders
- `UIText.table(for:)`, which returns a whole table

Parsing:

- Indented keys and keys with spaces
- Names above values, with blank lines or comments between them
- Byte order marks
- A value that's never closed no longer swallows a following key with spaces
- A line that merely ends in `*/` is no longer dropped

`UIText`:

- Windows-1252 files
- Values with no key, found by position from 0
- References between tables
- Faster lookups, because each table is parsed once

Placeholders:

- `%i`, `%u`, `%ld`, and `%.2d`
- `%%d` no longer uses up a variable

## 0.1.2

- `UIText` lookups from language catalog directories, searching beside the executable first
- Comments and unclosed values no longer run into later entries
- Parsing and file lookups are synchronous, and the async overloads are deprecated
- VS Code syntax highlighting

## 0.1.1

- Backwards compatibility with macOS 12 and older
- Asynchronous support

## 0.1.0

- Initial release
