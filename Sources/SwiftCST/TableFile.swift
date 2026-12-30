import Foundation

/// The parts of a table's file name, such as `#128#Animations.cst` or `_101_strings.cst`.
struct TableFileName {
  /// The character around the ID: `#` as Sims Steering Committee writes it, or `_` as The Sims
  /// Online does.
  let separator: Character

  /// The table's ID. Leading zeros don't count, so `_0101_strings.cst` is table 101.
  let id: Int

  /// Reads a file name, or returns `nil` if it follows neither pattern.
  init?(_ fileName: String) {
    let url = URL(fileURLWithPath: fileName)
    guard url.pathExtension.caseInsensitiveCompare("cst") == .orderedSame else {
      return nil
    }

    let name = url.deletingPathExtension().lastPathComponent
    guard let separator = name.first, separator == "#" || separator == "_" else {
      return nil
    }

    let digits = name.dropFirst().prefix { $0 != separator }
    guard digits.endIndex < name.endIndex,
      digits.allSatisfy({ $0.isASCII && $0.isNumber }),
      let id = Int(digits)
    else {
      return nil
    }

    self.separator = separator
    self.id = id
  }
}

/// Decodes a table's file as UTF-8, then as Windows-1252, the two encodings real tables use.
///
/// A file that is neither still loads, with replacement characters for its invalid bytes.
func decodedTableText(_ data: Data) -> String {
  String(data: data, encoding: .utf8)
    ?? String(data: data, encoding: .windowsCP1252)
    ?? String(decoding: data, as: UTF8.self)
}
