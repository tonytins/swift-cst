# Project Guidelines

## Project structure

SwiftCST is a general-purpose Swift library for Caret-Separated Text (`.cst`), by Tony Bark. CST is
a string-text format Maxis used in Sims Steering Committee (SSC) and later in The Sims Online (TSO)
for its interface text. The library has two layers: wrappers that load files, and the CST core they
read through.

This file holds the rules every change follows. Read the guide for the work at hand rather than all
of the docs.

| Working on | Read |
| --- | --- |
| How a table is read | [doc/CST.md](doc/CST.md) and [The format](#the-format) |
| The public API, or what a lookup returns | [Compatibility](#compatibility) and [REVIEW.md](REVIEW.md) |
| A guide, the tutorial, or an example | [Keeping docs current](#keeping-docs-current) |
| Editor support | [The format](#the-format), and the README beside each addon |

- **CST core** (`CST`, `CSTTable`) reads a document from a `String`. It is public so anyone can
  write their own wrapper, and it must not assume TSO's file layout. It owns comments, keys, values,
  placeholders, and malformed entries.
- **Wrappers** find tables on disk and answer lookups. They use only the core's public API, apart
  from the shared internal helpers in `TableFile.swift`, which read file names and decode files.
  - **`UIText`** mimics how TSO loads its text, and it may be TSO-specific. It owns TSO's file
    names, language directories, positions in key lookups, and references.
  - **`CSTDirectory`** and **`CSTLayers`** are the general loader, first built for SSC's `.dir`
    folders. They own both file name patterns and lookups through layers, and must not assume either
    game's meaning for a value.

Where things live:

- `Sources/SwiftCST` holds the library. Its documentation is in `SwiftCST.docc`.
- `Tests/SwiftCSTTests` covers the library's behavior.
- `Snippets` holds the code that the guides show, as programs.
- `Example` is a package of its own, and the post office that the tutorial finishes with.
- `addons` holds editor support: a Tree-sitter grammar, and extensions for Zed and VS Code.
- `doc` holds the specification and [the changelog](doc/changelog.md), and
  [doc/README.md](doc/README.md) lists the guides.

### Compatibility

Until 1.0 the API may change, with the change called out in the commit and the changelog. What a
lookup returns matters as much as the API: a program that builds and shows different text is broken.

- Older lookups return `*** MISSING ***` for a missing value, and stay that way. New ones return an
  optional, because a program can't tell a marker from real text.
- CI tests macOS, and builds and runs the documentation's code on Linux. Windows isn't checked, so
  don't say it works.

## Build and test

```sh
swift build                 # the library and the snippets; no new warnings
swift test                  # the tests
scripts/check-docs.sh       # runs the snippets, follows the tutorial, and compares Example with it
swift package generate-documentation --target SwiftCST --warnings-as-errors
```

- Passing tests don't show that a program can use a change. For one to the public API or to lookup
  results, also call the library from a small scratch package outside the repository.
- Check changes to how files are read against real tables when you have them. `SSC_GAME_DIR`,
  `TSO_GAME_DIR`, `TSO_CLASSIC_DIR`, and `TSO_BETA_DIR` point to local installs when they are set,
  and `swift test` then reads every table in them. Do not commit files from a game install.
- After changing `addons/tree-sitter-cst`, run `tree-sitter generate` and `tree-sitter test` there,
  then update `rev` in `addons/zed/extension.toml` to the new commit. CI doesn't check `addons`.
- Report the checks that ran and anything important that could not be checked, such as macOS from
  Linux. Do not turn an unchecked test into a completed result.

## Swift

- Follow the `swift-guidelines` and `swift-docc` skills in `.agents/skills`. Where they disagree
  with this file, this file wins.
- Match the package's Swift 6 language mode and its existing naming and formatting.
- Keep public APIs clear at the call site, and document all public behavior.
- Add focused tests when behavior changes.

## The format

[The CST specification](doc/CST.md) is the reference for how real files behave, and it labels how
sure each rule is. Change it along with any change to how files are read, and update both editor
grammars in `addons` to match. Tests read its example directly, so the page and the code can't
drift apart.

- **Never return another entry's text.** A wrong value is worse than a missing one.
- **Reading a table never fails.** Report a malformed entry and keep the rest of the table.
- **Hand values back untouched** unless asked to fill their placeholders, because some tables hold
  data rather than text for players.
- **Don't trust samples alone.** Hand-written ones tend to hold only the shapes their author already
  knows about.

## Dependencies

[swift-docc-plugin](https://github.com/swiftlang/swift-docc-plugin), which builds the documentation
and is no part of the library, and nothing else. Every dependency is one that programs using
SwiftCST inherit. Anything new needs Tony Bark's approval, goes in a change of its own, and is
called out in the commit message.

## Golden Rules

### Design process

- **Iterate.** A first design or name is a draft. Rebuild clumsy parts as understanding improves.
- **Ask when a decision is open**, and explain the reasoning behind what you suggest. A request that
  starts a discussion ("discuss", "brainstorm", a question) gets an answer, not code.
- **Do one thing.** Give each type, function, and script one clear purpose. Split separate jobs
  instead of growing an old one with unrelated options.
- **Start small and try it.** Build a prototype early, and keep it portable and understandable.
  Prefer reuse and plain formats over local efficiency or custom interfaces that trap the work.
- **Keep it simple.** When approaches meet the same need, prefer the one with fewer parts,
  assumptions, and special cases. Don't mistake less code or a direct first version for simplicity:
  choose the shape that is easiest to understand, change, and get right. Keep complexity when a real
  requirement needs it; don't add machinery for a feature the project doesn't need yet.
- **Keep the program in charge.** SwiftCST finds text and reports problems, and the program decides
  what they mean. Keep what's specific to one game in `UIText` or in that game.
- **Say what you're unsure of**: assumptions, unverified behavior, and what needs testing.

### Never crash (outranks feature work)

A crash in SwiftCST takes down the program using it, and tables are often written by translators and
modders who can't see why.

- Table contents, file names, keys, and variables must not reach code that assumes they are valid.
  Check sizes, indices, and numbers before using them. An empty table, a missing folder, and a value
  that never closes are all normal.
- Handle a failure where it happens and keep it local: one bad entry doesn't lose the table. Report
  it, and don't swallow it, substitute a silent default, or show success for a step that was skipped.
- Throw only when a file or folder can't be read. A missing value isn't an error.
- Bound every loop and every repeat that depends on a table. `UIText` follows one reference and
  stops, so a cycle can't hang it.
- Games look text up while they draw. Don't read a table from disk again once it's loaded.
- A new kind of failure needs a focused test that triggers it.

### Reduce cognitive complexity

- Write code so a reader can understand its behavior without carrying excessive detail in mind.
- Make the flow easy to follow: avoid deep nesting, hidden control flow, and compressed logic.
- Keep necessary complexity visible rather than hiding it behind indirection or shorter syntax.
- Refactor when the result is easier to understand, not merely shorter, and preserve behavior.

### Compose from separate parts

When a design gets complicated, look for two jobs being done as one. Pull them apart into small
pieces that each decide one thing, and build the whole by putting them together. `CSTDirectory`
reads one folder and knows nothing of others, and `CSTLayers` only decides which folder answers.

- **Give each decision one owner**, and have everything else ask it. Two places that both decide will
  disagree.
- **Split where things change for different reasons**: how a table is read, where its file is, and
  how its placeholders are filled.
- **Pass plain values between pieces.** If one has to know how the other works, the split is in the
  wrong place.
- **Keep the rule apart from what carries it out**, so the rule can be tested with no files.
- **Add a piece before another case.** When a third kind joins a rule written for two, take the rule
  out first.
- **Reach for a plain value first**, and a protocol once several kinds answer the same question.
- **Don't split to be tidy.** Something only ever changed, read, and tested with its neighbor belongs
  with it, and a layer that only passes things along separates nothing.

### Voice

Trust the reader. Lead with the outcome or decision, explain only what matters, and stop. Use clear,
direct language and avoid padding.

- State what happened. Don't add a reason when the fact already says it.
- Give a remedy only when it is not obvious and the reader needs it.
- Explain uncertainty and trade-offs when they affect a decision.
- Don't make software or an agent talk about itself.
- Don't explain what the reader already knows. Define a term only when they're meeting it for the
  first time and need it.
- Don't over-explain the work to prove it's thorough.

Some readers write or translate tables and have never seen Swift. Keep Swift's own words out of
[Writing CST files](Sources/SwiftCST/SwiftCST.docc/Articles/Writing-CST-Files.md). SwiftCST hands
problems over as values and the program words them, so give each one what it takes to say what's
wrong and where, such as a line, a key, or a file name.

### Credits

Describe SwiftCST in its own terms. Name Maxis's games where they explain the format or what a type
is for, and FreeSO where the two readers differ. Otherwise, give a larger work credit once, in
[the specification's history](doc/CST.md#history-and-acknowledgments). Credit directly derived code
beside it, in a comment.

## Keeping docs current

Describe only what works today.

- `SwiftCST.docc`: each public symbol has a comment, with its parameters and errors, and new types go
  in a group in `SwiftCST.md`.
- Code in a guide comes from `Snippets`, shown with `@Snippet` where it can be, so it's compiled. End
  a line that prints with `// Prints: ` and its output.
- In the tutorial, name each file by its path, and show a run as `$ swift run` with its output below.
  `Example` has to match where the tutorial finishes.
- `doc/CST.md` and the grammars in `addons` when how files are read changes.
- `doc/changelog.md` when callers would notice a change.
- [README.md](README.md) when a feature or the setup changes, [doc/README.md](doc/README.md) when a
  guide is added or moved, and this file when the layout or the rules change.

State breaking changes, new dependencies, and anything you couldn't check in the commit message. If
you notice a risk outside your task, report it rather than fixing it quietly.

See [REVIEW.md](REVIEW.md) for the project's review checklist.

## Personal configuration

Keep personal preferences and machine-specific guidance in git-ignored `*.local` files or folders,
such as `AGENTS.local.md` or `stash.local/`, rather than here. Check for relevant local guidance
before environment-specific work.
