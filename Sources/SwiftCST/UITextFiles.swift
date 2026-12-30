import Foundation

/// Finds the files that hold The Sims Online's tables.
struct UITextFiles: Sendable {
  /// The directories holding tables, searched in order. One that doesn't exist is skipped.
  let directories: [URL]

  /// Returns the file for a table, or `nil` if no directory has one.
  ///
  /// If several files in a directory have the ID, the first by name is returned. Files named with
  /// `#` are skipped, because The Sims Online only uses underscores.
  ///
  /// - Throws: An error if a directory exists but can't be read.
  func file(forTable id: Int) throws -> URL? {
    for directory in directories where FileManager.default.fileExists(atPath: directory.path) {
      let files = try FileManager.default.contentsOfDirectory(
        at: directory,
        includingPropertiesForKeys: nil,
        options: [.skipsHiddenFiles]
      )
      let matches = files.filter { file in
        guard let name = TableFileName(file.lastPathComponent) else { return false }
        return name.separator == "_" && name.id == id
      }

      if let first = matches.min(by: { $0.lastPathComponent < $1.lastPathComponent }) {
        return first
      }
    }

    return nil
  }
}
