// Reads every CST token, following doc/CST.md in the SwiftCST repository.

#include "tree_sitter/alloc.h"
#include "tree_sitter/parser.h"

// In the same order as `externals` in grammar.js.
enum TokenType {
  COMMENT,
  KEY,
  SEPARATOR,
  NAME,
  NOTE,
  OPEN,
  CONTENT,
  PLACEHOLDER,
  CLOSE,
  UNCLOSED,
};

typedef enum {
  LINE_START,
  // After text or a value, where a comment can't start.
  MID_LINE,
  // After a value on its line, where text describes that value.
  AFTER_VALUE,
  // After the number of a numbered key.
  BEFORE_SEPARATOR,
  AFTER_SEPARATOR,
  // After the number in a line that looks like a numbered key but has no value.
  IN_NOTE,
  IN_VALUE,
  // In a value, at the start of a comment line.
  IN_VALUE_AT_COMMENT,
  // In a value that was never closed, at the line holding the next entry.
  IN_VALUE_AT_ENTRY,
} State;

static bool is_line_break(int32_t c) { return c == '\n' || c == '\r' || c == 0x2028; }

static bool is_space(int32_t c) { return c == ' ' || c == '\t' || c == '\v' || c == '\f' || c == 0xA0; }

static bool is_digit(int32_t c) { return c >= '0' && c <= '9'; }

static bool at_line_end(TSLexer *lexer) { return lexer->eof(lexer) || is_line_break(lexer->lookahead); }

static void advance(TSLexer *lexer) { lexer->advance(lexer, false); }

static void advance_line_break(TSLexer *lexer) {
  bool is_return = lexer->lookahead == '\r';
  advance(lexer);
  if (is_return && lexer->lookahead == '\n') advance(lexer);
}

static void advance_line(TSLexer *lexer) {
  while (!at_line_end(lexer)) advance(lexer);
}

// Advances through the line holding `*/`.
static void advance_block_comment(TSLexer *lexer) {
  while (!lexer->eof(lexer)) {
    if (lexer->lookahead != '*') {
      advance(lexer);
      continue;
    }
    advance(lexer);
    if (lexer->lookahead == '/') break;
  }
  advance_line(lexer);
}

// Advances through a comment, or through a lone slash, which starts ordinary text.
static bool advance_comment(TSLexer *lexer) {
  if (lexer->lookahead == '#') {
    advance_line(lexer);
    return true;
  }
  if (lexer->lookahead != '/') return false;

  advance(lexer);
  if (lexer->lookahead == '/') {
    advance_line(lexer);
    return true;
  }
  if (lexer->lookahead == '*') {
    // The reader looks for `*/` anywhere in the line, so `/*/` is a whole comment.
    advance_block_comment(lexer);
    return true;
  }
  return false;
}

// Looks past blank lines and comments, from the end of a line, for a value with no text before it.
static bool is_followed_by_value(TSLexer *lexer) {
  while (!lexer->eof(lexer)) {
    if (is_line_break(lexer->lookahead) || is_space(lexer->lookahead)) {
      advance(lexer);
    } else if (lexer->lookahead == '^') {
      return true;
    } else if (!advance_comment(lexer)) {
      return false;
    }
  }
  return false;
}

// Looks at a line inside a value. One holding exactly two carets and nothing after them is a whole
// entry, so the value was never closed.
static State state_for_line_in_value(TSLexer *lexer) {
  while (is_space(lexer->lookahead)) advance(lexer);
  if (advance_comment(lexer)) return IN_VALUE_AT_COMMENT;

  int carets = 0;
  bool has_text_after = false;
  while (!at_line_end(lexer)) {
    if (lexer->lookahead == '^') {
      carets++;
      has_text_after = false;
    } else if (!is_space(lexer->lookahead)) {
      has_text_after = true;
    }
    advance(lexer);
  }
  return carets == 2 && !has_text_after ? IN_VALUE_AT_ENTRY : IN_VALUE;
}

static bool scan_placeholder(TSLexer *lexer) {
  advance(lexer);
  if (lexer->lookahead == '%') {
    advance(lexer);
    return true;
  }

  bool has_precision = lexer->lookahead == '.';
  if (has_precision) advance(lexer);
  bool has_digits = is_digit(lexer->lookahead);
  while (is_digit(lexer->lookahead)) advance(lexer);
  bool is_long = lexer->lookahead == 'l';
  if (is_long) advance(lexer);

  int32_t c = lexer->lookahead;
  bool is_conversion = c == 'd' || c == 'i' || c == 'u' || (c == 's' && !is_long);
  if (!is_conversion || (has_precision && !has_digits)) return false;
  advance(lexer);
  return true;
}

static bool finish(TSLexer *lexer, enum TokenType token, State *state, State next) {
  lexer->result_symbol = token;
  *state = next;
  return true;
}

static bool scan_in_value(TSLexer *lexer, State *state) {
  lexer->mark_end(lexer);

  if (*state == IN_VALUE_AT_ENTRY || lexer->eof(lexer)) {
    return finish(lexer, UNCLOSED, state, LINE_START);
  }

  if (*state == IN_VALUE_AT_COMMENT) {
    while (is_space(lexer->lookahead)) lexer->advance(lexer, true);
    advance_comment(lexer);
    lexer->mark_end(lexer);
    return finish(lexer, COMMENT, state, IN_VALUE);
  }

  if (lexer->lookahead == '^') {
    advance(lexer);
    lexer->mark_end(lexer);
    return finish(lexer, CLOSE, state, AFTER_VALUE);
  }

  if (lexer->lookahead == '%' && scan_placeholder(lexer)) {
    lexer->mark_end(lexer);
    return finish(lexer, PLACEHOLDER, state, IN_VALUE);
  }

  while (!at_line_end(lexer) && lexer->lookahead != '^' && lexer->lookahead != '%') advance(lexer);
  if (lexer->eof(lexer) || !is_line_break(lexer->lookahead)) {
    lexer->mark_end(lexer);
    return finish(lexer, CONTENT, state, IN_VALUE);
  }

  advance_line_break(lexer);
  lexer->mark_end(lexer);
  return finish(lexer, CONTENT, state, state_for_line_in_value(lexer));
}

// Advances to the next caret or line end, leaving the token's end after the last character that
// isn't a space.
static void advance_text(TSLexer *lexer) {
  while (!at_line_end(lexer) && lexer->lookahead != '^') {
    bool is_text = !is_space(lexer->lookahead);
    advance(lexer);
    if (is_text) lexer->mark_end(lexer);
  }
}

static bool scan_text(TSLexer *lexer, State *state) {
  bool is_after_value = *state == AFTER_VALUE;

  bool is_number = is_digit(lexer->lookahead);

  if (*state == LINE_START) {
    // This advances past a lone slash, which is part of the text.
    bool is_comment = advance_comment(lexer);
    lexer->mark_end(lexer);
    if (is_comment) return finish(lexer, COMMENT, state, MID_LINE);
  }

  if (is_number) {
    while (is_digit(lexer->lookahead)) advance(lexer);
    lexer->mark_end(lexer);

    if (lexer->lookahead == '.' || lexer->lookahead == ':') {
      advance(lexer);
      if (!is_digit(lexer->lookahead)) {
        // The token stays at the number, whatever the rest of the line turns out to be.
        while (!at_line_end(lexer) && lexer->lookahead != '^') advance(lexer);
        bool has_value = lexer->lookahead == '^' || (!is_after_value && is_followed_by_value(lexer));
        return has_value ? finish(lexer, KEY, state, BEFORE_SEPARATOR) : finish(lexer, NOTE, state, IN_NOTE);
      }
      lexer->mark_end(lexer);
    }
    while (is_space(lexer->lookahead)) advance(lexer);
    is_number = at_line_end(lexer);
  }

  advance_text(lexer);
  if (lexer->lookahead == '^') return finish(lexer, KEY, state, MID_LINE);
  if (is_after_value || !is_followed_by_value(lexer)) return finish(lexer, NOTE, state, MID_LINE);
  return finish(lexer, is_number ? KEY : NAME, state, MID_LINE);
}

void *tree_sitter_cst_external_scanner_create(void) { return ts_calloc(1, sizeof(State)); }

void tree_sitter_cst_external_scanner_destroy(void *payload) { ts_free(payload); }

unsigned tree_sitter_cst_external_scanner_serialize(void *payload, char *buffer) {
  buffer[0] = (char)*(State *)payload;
  return 1;
}

void tree_sitter_cst_external_scanner_deserialize(void *payload, const char *buffer, unsigned length) {
  *(State *)payload = length == 1 ? (State)buffer[0] : LINE_START;
}

bool tree_sitter_cst_external_scanner_scan(void *payload, TSLexer *lexer, const bool *valid_symbols) {
  (void)valid_symbols;
  State *state = payload;

  if (*state >= IN_VALUE) return scan_in_value(lexer, state);

  if (*state == BEFORE_SEPARATOR) {
    advance(lexer);
    lexer->mark_end(lexer);
    return finish(lexer, SEPARATOR, state, AFTER_SEPARATOR);
  }

  while (is_space(lexer->lookahead) || is_line_break(lexer->lookahead)) {
    if (is_line_break(lexer->lookahead)) *state = LINE_START;
    lexer->advance(lexer, true);
  }
  if (lexer->eof(lexer)) return false;

  if (lexer->lookahead == '^') {
    advance(lexer);
    lexer->mark_end(lexer);
    return finish(lexer, OPEN, state, IN_VALUE);
  }

  if (*state == AFTER_SEPARATOR || *state == IN_NOTE) {
    enum TokenType token = *state == IN_NOTE ? NOTE : NAME;
    advance_text(lexer);
    return finish(lexer, token, state, MID_LINE);
  }

  return scan_text(lexer, state);
}
