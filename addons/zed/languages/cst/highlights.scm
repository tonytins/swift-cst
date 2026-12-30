(comment) @comment

; Text outside values that isn't a key or a name is ignored, as comments are.
(note) @comment

(key) @property
(separator) @punctuation.delimiter
(name) @attribute

(value) @string
(value "^" @punctuation.special)
(placeholder) @string.special
