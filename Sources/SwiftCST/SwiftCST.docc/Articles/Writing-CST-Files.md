# Writing CST Files

Write a table by hand, for whoever writes or translates a program's text.

## Overview

A `.cst` file is plain text, so any editor will do. Save it as UTF-8. There's highlighting for
[VS Code](https://github.com/tonytins/swift-cst/tree/main/addons/vscode) and
[Zed](https://github.com/tonytins/swift-cst/tree/main/addons/zed), which helps you spot a
missing caret.

This table has every shape you're likely to need:

```
// The front desk. The program never sees this line.
title ^Post Office^
open sign ^We're open!^

mail ^You have %d new messages.^ The number is how many are unread.

rules
^No running.
No shouting.^

1. first window
^Stamps^
2. second window
^Parcels^
```

| Asking for | Finds |
| --- | --- |
| `title` | `Post Office` |
| `open sign` | `We're open!` |
| `mail` | `You have %d new messages.` |
| `rules` | `No running.` and `No shouting.`, on two lines |
| `1`, or `first window` | `Stamps` |
| `2`, or `second window` | `Parcels` |

### Values

A value is everything between two carets, exactly as you typed it. Spaces, blank lines, and line breaks
all count, so `^ Stamps ^` has a space on each side.

A value can't hold a caret, since there's no way to tell it from the end.

`%s`, `%d`, and the like are places the program fills in. Keep them when you translate, and keep them in
the same order, because they're filled from first to last. <doc:Filling-Placeholders> has more.

### Keys

A key is how the program asks for a value. It goes before the value on its line, or on the line above.
It can be a number, a word, or several words, and capitals matter.

- **Leave keys alone when you translate.** The program looks for them as they are.
- **Use each key once.** If two values share a key, the first is used, and the second is reported.
- **A number with a period or colon is a numbered key.** In `1. first window`, the key is `1`, and the rest
  is a name that works as well. A digit right after it, as in `1.5`, makes the whole text the key.

### Notes and comments

- **A line starting with `//` or `#` is a comment.** So is everything from a line starting with `/*`
  through the line with `*/`.
- **Text after a value, on its line, is a note.** That's a good place to tell a translator what a value is
  for.
- **Text on its own line becomes the name of the value below it**, if that value has no key on its line. Use
  `//` for a note that shouldn't.

Comments work inside a value too, so a value can't have a line starting with `#` or `//`. The line would
be left out.

### Naming the file

Name a file `_<number>_<name>.cst`, such as `_1_front desk.cst`. The program finds the table by its number,
so use each number once in a folder. The name is for people.
