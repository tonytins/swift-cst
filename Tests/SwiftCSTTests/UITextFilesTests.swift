import Foundation
import Testing

@testable import SwiftCST

struct UITextFilesTests {
  @Test
  func searchesDirectoriesInOrderAndTakesTheFirstName() throws {
    let base = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    let first = base.appendingPathComponent("first.dir", isDirectory: true)
    let second = base.appendingPathComponent("second.dir", isDirectory: true)
    defer { try? FileManager.default.removeItem(at: base) }

    for (directory, names) in [
      (first, ["_1_b.cst", "_1_a.cst", "#2#other.cst"]),
      (second, ["_1_0.cst", "_2_c.cst"]),
    ] {
      try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
      for name in names {
        try Data().write(to: directory.appendingPathComponent(name))
      }
    }

    let missing = base.appendingPathComponent("missing.dir", isDirectory: true)
    let files = UITextFiles(directories: [missing, first, second])
    let names = try [1, 2, 3].map { try files.file(forTable: $0)?.lastPathComponent }

    #expect(names == ["_1_a.cst", "_2_c.cst", nil])
  }
}
