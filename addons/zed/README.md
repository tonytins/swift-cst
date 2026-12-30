# CST for Zed

Support for Caret-Separated Text (`.cst`) files in [Zed](https://zed.dev), following
[the CST specification](../../doc/CST.md). It isn't in Zed's extension gallery, so load it from here.

- **Highlighting** for keys, names, values, placeholders such as `%s` and `%02d`, and comments.
  Notes, which readers ignore, look like comments.
- **An outline** of every entry with a key or name.
- **Editing:** matches carets, closes one as you type it, and toggles `//` comments.

It doesn't check files for mistakes or offer completion.

## Install it

1. Install Rust with [rustup](https://www.rust-lang.org/tools/install), which Zed asks for to
   build any extension.
2. In Zed, run **zed: install dev extension** and choose `addons/zed`.

Zed downloads the grammar from GitHub, and the tools to build it the first time.

## Work on it

The queries and settings are in `languages/cst`. The grammar is in
[`addons/tree-sitter-cst`](../tree-sitter-cst/README.md), and Zed builds it from the commit that
`rev` names in `extension.toml`, not from your working copy. After changing it, commit the grammar,
then put that commit in `rev`.

To try a commit you haven't pushed, point `repository` at your own copy, such as
`file:///path/to/swift-cst`. If Zed has built the extension before, delete `addons/zed/grammars`
first. Change `repository` back before committing.
