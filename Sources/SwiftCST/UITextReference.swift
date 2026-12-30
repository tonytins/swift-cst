import Foundation

/// A value that stands for an entry in another table, as some of The Sims Online's do.
///
/// It's written as `<cst><cst_id>276</cst_id><string_id>1</string_id></cst>` after a U+0002 control
/// character.
struct UITextReference {
  /// The ID of the table holding the entry.
  let table: Int

  /// The entry's key, name, or position.
  let key: String

  /// Reads a value, or returns `nil` if it's ordinary text.
  init?(_ value: String) {
    guard value.hasPrefix("\u{2}<cst>"),
      let table = Self.enclosedText(in: value, tag: "cst_id").flatMap({ Int($0) }),
      let key = Self.enclosedText(in: value, tag: "string_id")
    else {
      return nil
    }

    self.table = table
    self.key = key
  }

  private static func enclosedText(in value: String, tag: String) -> String? {
    guard let open = value.range(of: "<\(tag)>"),
      let close = value.range(of: "</\(tag)>", range: open.upperBound..<value.endIndex)
    else {
      return nil
    }

    return String(value[open.upperBound..<close.lowerBound])
  }
}
