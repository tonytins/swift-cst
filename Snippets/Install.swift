// Reading an install's tables, for Loading The Sims Online's Text.

// snippet.hide
import Foundation
import SwiftCST

// A made-up install, with the layout and shapes of a real one.
let scratch = FileManager.default.temporaryDirectory
  .appendingPathComponent("SwiftCST-\(UUID().uuidString)", isDirectory: true)
defer { try? FileManager.default.removeItem(at: scratch) }
let gameData = scratch.appendingPathComponent("gamedata", isDirectory: true)
let tables = [
  "english.dir/_1_mail.cst": "1 ^Mail^\n2 ^You have %d new messages.^\nno mail ^No mail today.^\n",
  "french.dir/_1_mail.cst": "1 ^Courrier^\n",
  "english.dir/_2_credits.cst": "^First^\n^Second^\n^Third^\n",
  "english.dir/_3_toolbar.cst":
    "1 ^\u{2}<cst><cst_id>1</cst_id><string_id>1</string_id></cst>^\n",
]
for (path, content) in tables {
  let file = gameData.appendingPathComponent("uitext/\(path)")
  try FileManager.default.createDirectory(
    at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
  try Data(content.utf8).write(to: file)
}
// snippet.show
// snippet.open
let text = UIText(gameData: gameData)
// snippet.lookup
if let mail = try text.textIfPresent(for: 1, key: 2, variables: 5) {
  print(mail)  // Prints: You have 5 new messages.
}
// snippet.position
if let second = try text.textIfPresent(for: 2, key: 1) {
  print(second)  // Prints: Second
}
// snippet.reference
if let button = try text.textIfPresent(for: 3, key: 1) {
  print(button)  // Prints: Mail
}
// snippet.language
let french = UIText(gameData: gameData, language: "french")

for (id, key) in [(1, 1), (1, 2)] {
  let found =
    try french.textIfPresent(for: id, key: key)
    ?? text.textIfPresent(for: id, key: key)
  print(found ?? "Nothing")
}
// Prints: Courrier
// Prints: You have %d new messages.
// snippet.table
if let credits = try text.table(for: 2) {
  for entry in credits.entries {
    print(entry.value ?? "Never closed")
  }
}
// Prints: First
// Prints: Second
// Prints: Third
// snippet.end
