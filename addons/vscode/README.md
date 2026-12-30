# CST Language Support for VS Code

Syntax highlighting for Caret-Separated Text (`.cst`) files, following
[the CST specification](../../doc/CST.md). It isn't on the Marketplace, so load it from here.

- **Highlighting** for keys, numbered keys such as `9.A label`, values, placeholders such as
  `%s` and `%02d`, and comments. A value that's never closed stops before the next whole entry,
  so one missing caret doesn't recolour the rest of the file.
- **Editing:** toggles `//` comments, and closes a caret as you type one.

It doesn't check files for mistakes or offer completion.

## Install it

In VS Code, run **Developer: Install Extension from Location...** and choose `addons/vscode`.

## Work on it

Open `addons/vscode` in VS Code and press F5, which opens a second window with the extension
loaded. **Developer: Inspect Editor Tokens and Scopes** shows what the grammar made of any text.

## Limits

VS Code's grammars read one line at a time, so this one can't see whether a value follows a line
of text. A single word on its own line is coloured as a key or name. A line with spaces is taken
for a note and left plain, even when it's a value's name. The Zed extension doesn't have this limit.
