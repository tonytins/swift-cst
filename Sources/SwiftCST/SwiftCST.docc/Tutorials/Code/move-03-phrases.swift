import Foundation
import SwiftCST

/// What the post office says.
struct Phrases {
  private let catalog = UIText(language: "english", basePath: URL(fileURLWithPath: "Text"))

  /// Returns the text for a key, or the key in brackets if there's none.
  func text(_ key: String, _ variables: any CustomStringConvertible...) throws -> String {
    try catalog.textIfPresent(for: 1, key: key, with: variables) ?? "[\(key)]"
  }
}
