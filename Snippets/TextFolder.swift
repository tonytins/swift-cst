// Reading tables kept in a folder, for Getting Started.

// snippet.hide
import Foundation

let scratch = FileManager.default.temporaryDirectory
  .appendingPathComponent("SwiftCST-\(UUID().uuidString)", isDirectory: true)
let folder = scratch.appendingPathComponent("Text", isDirectory: true)
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: scratch) }
try Data("title ^Post Office^\nmail ^You have %d new messages.^\n".utf8)
  .write(to: folder.appendingPathComponent("_1_post office.cst"))
guard FileManager.default.changeCurrentDirectoryPath(scratch.path) else {
  fatalError("Can't work in \(scratch.path)")
}
// snippet.show
// snippet.whole
import Foundation
import SwiftCST

let text = UIText(directory: URL(fileURLWithPath: "Text"))

if let mail = try text.textIfPresent(for: 1, key: "mail", variables: 5) {
  print(mail)  // Prints: You have 5 new messages.
}
// snippet.end
