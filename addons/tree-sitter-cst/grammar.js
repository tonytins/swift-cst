/// <reference types="tree-sitter-cli/dsl" />
// @ts-check

// Whether text is a key, a name, or a note depends on where its line starts and what follows it,
// so src/scanner.c reads every token and these rules only group them.
module.exports = grammar({
  name: 'cst',

  externals: $ => [
    $.comment,
    $.key,
    $._separator,
    $.name,
    $.note,
    $._open,
    $._content,
    $.placeholder,
    $._close,
    $._unclosed,
  ],

  extras: $ => [/\s/, $.comment],

  rules: {
    document: $ => repeat(choice($.entry, $.note)),

    entry: $ => seq(
      optional(choice(
        seq(
          field('key', $.key),
          optional(seq(alias($._separator, $.separator), optional(field('name', $.name)))),
        ),
        field('name', $.name),
      )),
      field('value', $.value),
    ),

    value: $ => seq(
      alias($._open, '^'),
      repeat(choice($._content, $.placeholder)),
      choice(alias($._close, '^'), $._unclosed),
    ),
  },
});
