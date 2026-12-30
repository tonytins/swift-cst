# Filling Placeholders

Put names and numbers into a value, and know what happens when they don't match.

## Overview

A value can leave places for a program to fill, written as C's `printf` does. ``CST/format(_:with:)`` fills
them in order:

@Snippet(path: "Placeholders", slice: "fill")

``UIText`` does the same with the `variables` you give a lookup. ``CSTTable`` and ``CSTLayers`` return
values as they're written, because some tables hold data where a `%` means something else.

If your variables are already in an array, use ``UIText/textIfPresent(for:key:with:)``. The `variables`
version would take the whole array as one.

### Line numbers up

A placeholder for a number can ask for a width. Text is never padded, and nothing is ever cut short:

@Snippet(path: "Placeholders", slice: "pad")

``CST/format(_:with:)`` lists every placeholder and what it does with a short number.
A width over 4,095 is taken for a mistake, and that placeholder stays as it's written.

### Show a percent sign

Write `%%` for a percent sign. A `%` that isn't part of a placeholder is left alone, which The Sims Online's
own text relies on:

@Snippet(path: "Placeholders", slice: "percent")

### When they don't match

A placeholder with nothing left to fill it stays as it is, so the mistake shows. Anything extra is ignored:

@Snippet(path: "Placeholders", slice: "missing")

What you fill in isn't searched for placeholders, so it's safe to pass a name that someone typed:

@Snippet(path: "Placeholders", slice: "once")

> Important: Placeholders have no numbers of their own, so a translation can't put them in another order.
> Word the value so that the order works in each language, or split it into several.
