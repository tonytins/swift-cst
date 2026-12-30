# Layering Folders

Lay one folder of tables over another, so that it only has to hold what's different.

## Overview

Sims Steering Committee has a table of animations that everyone shares, and one for each person with only
the animations that are their own. A mod for a game works the same way.

``CSTDirectory`` reads all the tables in one folder, and ``CSTLayers`` looks through several, from the top
down:

@Snippet(path: "Layers", slice: "layer")

These tables have no keys, so the values are found by position, counting from 0. For tables with keys, use
``CSTLayers/value(inTable:forKey:treatingEmptyAsMissing:)``.

### Decide what an empty value means

An empty value, `^^`, is real text in most tables. In the ones Sims Steering Committee has for each person, it
means "use the one below".
Only you know which kind you have, so say so when you look it up:

@Snippet(path: "Layers", slice: "empty")

### Add and remove a layer

``CSTLayers/layers`` is an array. Taking a layer out leaves the others as they were, with nothing to undo. A
layer doesn't have to come from files:

@Snippet(path: "Layers", slice: "mod")

### What to know

- **Files are named `#<id>#<name>.cst` or `_<id>_<name>.cst`.** Any others are skipped, and so are folders
  inside the folder.
- **Two files with the same ID are a problem, not an error.** The first by name is used, and
  ``CSTDirectory/problems`` lists the others.
- **Everything is read at the start.** Later changes to the files aren't seen, and lookups never touch the disk.
- **Values come back as written.** Fill placeholders with ``CST/format(_:with:)``. Values that point to another
  table, as The Sims Online's can, aren't followed. ``UIText`` does that.
