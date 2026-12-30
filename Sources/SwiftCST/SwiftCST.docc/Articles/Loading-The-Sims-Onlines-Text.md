# Loading The Sims Online's Text

Read the interface text of an install, or of your own program laid out the same way.

## Overview

``UIText`` finds tables as the game does. Give it an install's `gamedata` folder:

@Snippet(path: "Install", slice: "open")

New & Improved keeps a folder for each language, such as `uitext/english.dir`. Earlier versions have one
language, in `uitext.dir`. ``UIText/init(gameData:language:)`` reads whichever it finds, and SwiftCST comes
with no text from the games.

### Look up text

Ask by the table's ID, which is the number in its file's name, and a key:

@Snippet(path: "Install", slice: "lookup")

``UIText/textIfPresent(for:key:variables:)`` returns `nil` when there's no such text. The older
``UIText/text(for:key:variables:)-8isj2`` returns `*** MISSING ***`, which a program can't tell from real
text.

A value with no key can be found by its position in the table, counting every value from 0. The key a file
gives a value always wins over a position:

@Snippet(path: "Install", slice: "position")

> Note: Counting from 0 is what FreeSO does. Nothing found in the game's files settles whether the game does
> too, as the [CST specification](https://github.com/tonytins/swift-cst/blob/main/doc/CST.md) explains.

Some of New & Improved's values only point to a value in another table. You get the text they point to:

@Snippet(path: "Install", slice: "reference")

### Use another language

Each `UIText` reads one language, and doesn't fall back to another. Make one for each, and ask them in turn:

@Snippet(path: "Install", slice: "language")

### Read a whole table

Some tables are read in order, such as the credits. ``UIText/table(for:)`` gives you all of one, with its
``CSTTable/problems``:

@Snippet(path: "Install", slice: "table")

Values here are as written. Pointers to other tables aren't followed, and placeholders aren't filled.

### Use the layout for your own text

| Where your tables are | Use |
| --- | --- |
| In one folder | ``UIText/init(directory:)`` |
| In a folder for each language, such as `english.dir` | ``UIText/init(language:basePath:)`` |
| In those language folders, in a `uitext` folder beside your program or in an app's resources | ``UIText/init(language:basePath:)``, without `basePath` |

Each table is read once, the first time it's needed, so a change to its file isn't seen until you make a new
`UIText`.
