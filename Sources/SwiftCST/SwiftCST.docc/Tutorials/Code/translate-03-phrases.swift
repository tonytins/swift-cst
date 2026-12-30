import Foundation
import SwiftCST

/// What the post office says, in the first language that has it.
struct Phrases {
  private let catalogs: [UIText]

  /// Creates phrases in a language, with English for anything it doesn't have.
  init(language: String) {
    let languages = language == "english" ? ["english"] : [language, "english"]
    catalogs = languages.map { UIText(language: $0, basePath: URL(fileURLWithPath: "Text")) }
  }

  /// Returns the text for a key, or the key in brackets if no language has it.
  func text(_ key: String, _ variables: any CustomStringConvertible...) throws -> String {
    for catalog in catalogs {
      if let text = try catalog.textIfPresent(for: 1, key: key, with: variables) {
        return text
      }
    }
    return "[\(key)]"
  }
}
