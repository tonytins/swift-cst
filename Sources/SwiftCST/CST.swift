import Foundation

let missingMessage = "*** MISSING ***"

/// Reads single values from CST text and fills their placeholders.
///
/// ``parse(_:key:variables:)-g8rr`` reads the whole document on every call and returns
/// `*** MISSING ***` for a missing key. To look up several values, or to tell a missing value from
/// real text, read the document once into a ``CSTTable``.
public struct CST {
  private static func parseContent(
    _ content: String,
    key: some CustomStringConvertible,
    variables: [any CustomStringConvertible]
  ) -> String {
    format(CSTTable(content).value(forKey: key) ?? missingMessage, with: variables)
  }
}

// MARK: - Public API

extension CST {
  /// Fills a value's placeholders with variables, in order.
  ///
  /// Use this on values read from a table, which are handed back untouched. Placeholders follow
  /// C's `printf`:
  ///
  /// | Placeholder | Fills in | 7 becomes |
  /// | --- | --- | --- |
  /// | `%s` | Text | `7` |
  /// | `%d`, `%i`, `%u`, `%ld` | A number | `7` |
  /// | `%3d` | A number, at least 3 characters, filled with spaces | `  7` |
  /// | `%03d` | A number, at least 3 characters, filled with zeros | `007` |
  /// | `%.3d` | A number, at least 3 digits | `007` |
  /// | `%%` | One percent sign, using no variable | |
  ///
  /// A placeholder with no variable left stays as written, so a mistake is visible, and any other
  /// use of `%` is left alone. A number placeholder wider than 4,095 also stays as written, but
  /// uses its variable, so the ones after it still get theirs.
  ///
  /// ```swift
  /// CST.format("Lot %s has %03d visitors", with: ["Alpha", 7])
  /// // "Lot Alpha has 007 visitors"
  /// ```
  ///
  /// - Parameters:
  ///   - value: The text to fill.
  ///   - variables: The values for the placeholders, in order.
  /// - Returns: The filled text.
  public static func format(
    _ value: String,
    with variables: [any CustomStringConvertible]
  ) -> String {
    VariableInterpolator().substitute(value, with: variables.map { String(describing: $0) })
  }

  /// Returns the value for a key in a document, with its placeholders filled.
  ///
  /// The document is read on every call. A key that's missing, or whose value was never closed,
  /// returns `*** MISSING ***`, which can't be told apart from a value with that text. Use
  /// ``CSTTable/value(forKey:)`` to get `nil` instead.
  ///
  /// - Parameters:
  ///   - content: The text of the CST document.
  ///   - key: The key or name to find.
  ///   - variables: The values for the value's placeholders, in order, as
  ///     ``format(_:with:)`` describes.
  /// - Returns: The filled value, or `*** MISSING ***` if there is none.
  public static func parse(
    _ content: String,
    key: some CustomStringConvertible,
    variables: any CustomStringConvertible...
  ) -> String {
    parseContent(content, key: key, variables: variables)
  }

  /// Returns the value for a key in a document, with its placeholders filled.
  ///
  /// This `async` overload is kept for source compatibility. Reading is synchronous, so call
  /// ``parse(_:key:variables:)-g8rr`` instead.
  ///
  /// - Parameters:
  ///   - content: The text of the CST document.
  ///   - key: The key or name to find.
  ///   - variables: The values for the value's placeholders, in order, as
  ///     ``format(_:with:)`` describes.
  /// - Returns: The filled value, or `*** MISSING ***` if there is none.
  @available(*, deprecated, message: "Parsing is synchronous; use the synchronous overload.")
  public static func parse(
    _ content: String,
    key: some CustomStringConvertible,
    variables: any CustomStringConvertible...
  ) async -> String {
    parseContent(content, key: key, variables: variables)
  }
}
