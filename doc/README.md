# SwiftCST's Documentation

The guides and the API are on [the documentation site](https://tonytins.github.io/swift-cst/documentation/swiftcst/):

- [Getting started](https://tonytins.github.io/swift-cst/documentation/swiftcst/getting-started)
- [Open a post office](https://tonytins.github.io/swift-cst/tutorials/swiftcst), a tutorial
- [Writing CST files](https://tonytins.github.io/swift-cst/documentation/swiftcst/writing-cst-files), for whoever writes or translates the text
- [Filling placeholders](https://tonytins.github.io/swift-cst/documentation/swiftcst/filling-placeholders)
- [When a table has mistakes](https://tonytins.github.io/swift-cst/documentation/swiftcst/when-a-table-has-mistakes)
- [Loading The Sims Online's text](https://tonytins.github.io/swift-cst/documentation/swiftcst/loading-the-sims-onlines-text)
- [Layering folders](https://tonytins.github.io/swift-cst/documentation/swiftcst/layering-folders), such as a mod's over a game's

Their source is in [`SwiftCST.docc`](../Sources/SwiftCST/SwiftCST.docc), and the code they show is in
[`Snippets`](../Snippets). To read them from your own copy, this serves them at
`http://localhost:8000/documentation/swiftcst`:

```sh
swift package --disable-sandbox preview-documentation --target SwiftCST
```

This folder has the rest:

- [The CST specification](CST.md) says how the format works, and how sure each rule is.
- [The changelog](changelog.md) has what's new in each release.
