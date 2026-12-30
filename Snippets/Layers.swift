// Laying one folder of tables over another, for Layering Folders.

// snippet.hide
import Foundation
import SwiftCST

// Made-up tables, laid out as Sims Steering Committee's are.
let scratch = FileManager.default.temporaryDirectory
  .appendingPathComponent("SwiftCST-\(UUID().uuidString)", isDirectory: true)
defer { try? FileManager.default.removeItem(at: scratch) }
let globalFolder = scratch.appendingPathComponent("Global.dir", isDirectory: true)
let rossFolder = scratch.appendingPathComponent("ross.dir", isDirectory: true)
for (folder, content) in [
  (globalFolder, "^stand^\n^walk^\n^wave^\n"),
  (rossFolder, "^^\n^ross-walk^\n"),
] {
  try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
  try Data(content.utf8).write(to: folder.appendingPathComponent("#130#animations.cst"))
}
// snippet.show
// snippet.layer
let global = try CSTDirectory(contentsOf: globalFolder)
let ross = try CSTDirectory(contentsOf: rossFolder)
var animations = CSTLayers([ross, global])

print(animations.value(inTable: 130, atPosition: 1) ?? "None")
// Prints: ross-walk
print(animations.value(inTable: 130, atPosition: 2) ?? "None")
// Prints: wave
// snippet.empty
let asWritten = animations.value(inTable: 130, atPosition: 0)
print(asWritten == "")  // Prints: true

let filledIn = animations.value(
  inTable: 130, atPosition: 0, treatingEmptyAsMissing: true)
print(filledIn ?? "None")  // Prints: stand
// snippet.mod
let sillyWalks = CSTDirectory(tables: [130: CSTTable("^^\n^silly-walk^")])
animations.layers.insert(sillyWalks, at: 0)
print(animations.value(inTable: 130, atPosition: 1) ?? "None")
// Prints: silly-walk

animations.layers.removeFirst()
print(animations.value(inTable: 130, atPosition: 1) ?? "None")
// Prints: ross-walk
// snippet.end
