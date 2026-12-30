# Tree-sitter Grammar for CST

A [Tree-sitter](https://tree-sitter.github.io) grammar for Caret-Separated Text (`.cst`),
following [the CST specification](../../doc/CST.md). The [Zed extension](../zed/README.md) uses it.

| Node | What it is |
| --- | --- |
| `entry` | A `value`, with its `key` and `name` fields if it has them |
| `key` | Text before a value on its line, or a number on the line above |
| `separator` | The period or colon after a numbered key |
| `name` | Other text on the line above a value, or a numbered key's label |
| `value` | The text between two carets, with any `placeholder` and `comment` inside it |
| `note` | Text that belongs to no value, which readers ignore |

Any text is valid CST, so a parse never has an error. A value that's never closed ends before the
next line that holds a whole entry, or at the end of the file, and has no closing `^`.

The grammar differs from SwiftCST in one case: when a value is never closed, the last line read
into it stays part of the value, where SwiftCST also gives it to the next entry as a key or name.

## Work on it

Install the [Tree-sitter CLI](https://tree-sitter.github.io/tree-sitter/creating-parsers/1-getting-started.html),
then run these here:

```sh
tree-sitter generate   # After changing grammar.js
tree-sitter test       # Checks test/corpus
```

`src/scanner.c` is written by hand and does most of the reading. The other files in `src` are
generated. Commit them too, because editors build from them.
