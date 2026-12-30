# When a Table Has Mistakes

Find out what's wrong with a table, and tell the person who can fix it.

## Overview

Reading a table never fails. What's wrong is listed in ``CSTTable/problems``, with the line it's on:

@Snippet(path: "Mistakes", slice: "problems")

Everything else still works, and a broken entry is missing rather than wrong:

@Snippet(path: "Mistakes", slice: "rest")

Show the problems to whoever writes the text, such as in a log or a test, rather than to the people using your
program.

### What counts as a problem

| Problem | What happens |
| --- | --- |
| ``CSTTable/Problem/unclosedValue(line:)`` | The value is missing. The table picks up at the next line that holds a whole entry |
| ``CSTTable/Problem/repeatedKey(_:line:)`` | The first value with the key is used |
| ``CSTDirectory/Problem/repeatedTable(_:file:)`` | The first file with the ID is used, in order of their names |

The line for a value that's never closed is where the value starts, which is where to look for the missing
caret. A value that was never closed keeps its place in ``CSTTable/entries``, so the positions of the others
don't change.

### What isn't one

These can't be told from what the author meant, so they aren't reported:

- **A key nobody asks for.** A misspelled key is only noticed when a lookup returns `nil`.
- **A placeholder that was lost in translation.** <doc:Filling-Placeholders> says what happens to the variables.
- **A comment that was meant as text.** A line in a value that starts with `#` or `//` is left out.

### What's thrown

Only the disk can cause an error. ``CSTDirectory/init(contentsOf:)`` throws if it can't read the folder, or a
table in it.

``UIText`` is easier on what isn't there: a missing folder or table is only missing text, and it throws when
one exists but can't be read. If every lookup comes back `nil`, check the path you gave it first.
