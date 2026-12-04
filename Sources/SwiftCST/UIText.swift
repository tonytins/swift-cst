import Foundation

/// Tables already read from disk, shared by copies of a `UIText`.
///
/// `NSLock` guards every access to `tables`, which is what makes `@unchecked Sendable` safe.
private final class LoadedTables: @unchecked Sendable {
  private let lock = NSLock()
  private var tables: [Int: CSTTable] = [:]

  subscript(id: Int) -> CSTTable? {
    get {
      lock.lock()
      defer { lock.unlock() }
      return tables[id]
    }
    set {
      lock.lock()
      defer { lock.unlock() }
      tables[id] = newValue
    }
  }
}

/// Looks up translated strings in language-specific CST files, the way The Sims Online does.
///
/// Each table is a file named `_<id>_<name>.cst` in a language directory. New & Improved keeps its
/// tables in `gamedata/uitext/<language>.dir`, and earlier versions have one language in
/// `gamedata/uitext.dir`. ``init(gameData:language:)`` reads either.
///
/// Each table is read once, so changes to a file after its first lookup aren't seen. Copies of a
/// catalog share the tables already read.
///
/// ```swift
/// let text = UIText(gameData: gameData)
/// let title = try text.textIfPresent(for: 101, key: 1) ?? "Untitled"
/// ```
public struct UIText: Sendable {
  /// The name of the language directory to search, without `.dir`, such as `english`.
  ///
  /// It's `uitext` for an install with one language, and empty for a catalog made with
  /// ``init(directory:)``.
  public let language: String

  /// The directory holding the language directories.
  ///
  /// For a catalog made with ``init(directory:)``, it's the directory holding the tables.
  public let basePath: URL

  /// Creates a text catalog for a language directory under a base directory.
  ///
  /// A table that isn't in `basePath` is looked for in the same language directory in the app
  /// bundle's `uitext` resources.
  ///
  /// - Parameters:
  ///   - language: The language directory's name without `.dir`.
  ///   - basePath: The directory holding the language directories. By default, it's a `uitext`
  ///     directory beside the running executable.
  public init(
    language: String = "english",
    basePath: URL? = nil
  ) {
    let executableDirectory =
      Bundle.main.executableURL?.deletingLastPathComponent()
      ?? URL(
        fileURLWithPath: FileManager.default.currentDirectoryPath,
        isDirectory: true
      )

    self.init(
      language: language,
      basePath: basePath
        ?? executableDirectory.appendingPathComponent("uitext", isDirectory: true),
      fallbackPath: (Bundle.main.resourceURL ?? Bundle.main.bundleURL)
        .appendingPathComponent("uitext", isDirectory: true)
    )
  }

  /// Creates a text catalog for an install's game data, in either layout.
  ///
  /// New & Improved's `uitext/<language>.dir` is used when it exists. Otherwise this reads the
  /// earlier single-language `uitext.dir`, where `language` doesn't apply, and ``language`` is
  /// `uitext`. Only the install is searched, not the app bundle. When neither directory exists,
  /// every lookup misses.
  ///
  /// - Parameters:
  ///   - gameData: The install's `gamedata` directory.
  ///   - language: The language directory's name without `.dir`.
  public init(gameData: URL, language: String = "english") {
    let languages = gameData.appendingPathComponent("uitext", isDirectory: true)
    let languageDirectory = languages.appendingPathComponent("\(language).dir", isDirectory: true)

    if FileManager.default.fileExists(atPath: languageDirectory.path) {
      self.init(language: language, basePath: languages, fallbackPath: nil)
    } else {
      self.init(language: "uitext", basePath: gameData, fallbackPath: nil)
    }
  }

  /// Creates a text catalog for a directory holding the tables themselves.
  ///
  /// Use this when there's no language directory, such as for a game's own `uitext` folder. Only
  /// this directory is searched, not the app bundle. When it doesn't exist, every lookup
  /// misses.
  ///
  /// - Parameter directory: The directory holding files named `_<id>_<name>.cst`.
  public init(directory: URL) {
    language = ""
    basePath = directory
    searchDirectories = [directory]
  }

  /// The directories holding tables, searched in order.
  private let searchDirectories: [URL]

  private let tables = LoadedTables()

  init(language: String, basePath: URL, fallbackPath: URL?) {
    self.language = language
    self.basePath = basePath
    searchDirectories = [basePath, fallbackPath].compactMap {
      $0?.appendingPathComponent("\(language).dir", isDirectory: true)
    }
  }

  /// Returns a translated string, or a marker when it's missing.
  ///
  /// A value with no key of its own can also be found by its position among the table's values,
  /// from 0. A value that refers to an entry in another table returns that entry's text.
  ///
  /// When the string is missing, this returns `*** MISSING ***`, the same marker as
  /// ``CST/parse(_:key:variables:)-g8rr``. Use ``textIfPresent(for:key:variables:)`` to get
  /// `nil` instead.
  ///
  /// - Parameters:
  ///   - id: The table's ID, the number in its file name.
  ///   - key: The key or name to find, or a position for a value with no key of its own.
  ///   - variables: The values for the string's placeholders, in order, as
  ///     ``CST/format(_:with:)`` describes.
  /// - Returns: The string, or `*** MISSING ***` if it's missing.
  /// - Throws: An error if a language directory or the table's file can't be read.
  public func text(
    for id: Int,
    key: some CustomStringConvertible,
    variables: any CustomStringConvertible...
  ) throws -> String {
    try loadText(for: id, key: key, variables: variables)
  }

  /// Returns a translated string, or `nil` when it's missing.
  ///
  /// This finds the same string as ``text(for:key:variables:)-8isj2``, which returns a marker
  /// instead, so use this one when a program needs to tell a missing string from real text. It's
  /// `nil` when:
  ///
  /// - The table or key is missing.
  /// - The value was never closed.
  /// - The value refers to another table's entry, and that entry is missing or refers to another
  ///   entry itself.
  ///
  /// - Parameters:
  ///   - id: The table's ID, the number in its file name.
  ///   - key: The key or name to find, or a position for a value with no key of its own.
  ///   - variables: The values for the string's placeholders, in order, as
  ///     ``CST/format(_:with:)`` describes.
  /// - Returns: The string, or `nil` if it's missing.
  /// - Throws: An error if a language directory or the table's file can't be read.
  public func textIfPresent(
    for id: Int,
    key: some CustomStringConvertible,
    variables: any CustomStringConvertible...
  ) throws -> String? {
    try lookUpText(for: id, key: key, variables: variables)
  }

  /// Returns a translated string, or `nil` when it's missing, filling its placeholders from an
  /// array.
  ///
  /// This is ``textIfPresent(for:key:variables:)`` for a wrapper that already holds its variables
  /// in an array, which a variadic parameter can't take. It has its own label because Swift would
  /// otherwise pass the whole array to the variadic version as one variable.
  ///
  /// - Parameters:
  ///   - id: The table's ID, the number in its file name.
  ///   - key: The key or name to find, or a position for a value with no key of its own.
  ///   - variables: The values for the string's placeholders, in order, as
  ///     ``CST/format(_:with:)`` describes.
  /// - Returns: The string, or `nil` if it's missing.
  /// - Throws: An error if a language directory or the table's file can't be read.
  public func textIfPresent(
    for id: Int,
    key: some CustomStringConvertible,
    with variables: [any CustomStringConvertible]
  ) throws -> String? {
    try lookUpText(for: id, key: key, variables: variables)
  }

  /// Returns a translated string, or a marker when it's missing.
  ///
  /// This `async` overload is kept for source compatibility. Lookups are synchronous, so call
  /// ``text(for:key:variables:)-8isj2`` instead.
  ///
  /// - Parameters:
  ///   - id: The table's ID, the number in its file name.
  ///   - key: The key or name to find, or a position for a value with no key of its own.
  ///   - variables: The values for the string's placeholders, in order, as
  ///     ``CST/format(_:with:)`` describes.
  /// - Returns: The string, or `*** MISSING ***` if it's missing.
  /// - Throws: An error if a language directory or the table's file can't be read.
  @available(
    *, deprecated, message: "UIText file lookup is synchronous; use the synchronous overload."
  )
  public func text(
    for id: Int,
    key: some CustomStringConvertible,
    variables: any CustomStringConvertible...
  ) async throws -> String {
    try loadText(for: id, key: key, variables: variables)
  }

  /// Returns the table with an ID, reading its file the first time.
  ///
  /// The first successful read is kept, so later lookups don't touch the disk. A table that isn't
  /// found is looked for again on the next call.
  ///
  /// - Parameter id: The table's ID, the number in its file name.
  /// - Returns: The table, or `nil` if no file has this ID.
  /// - Throws: An error if a language directory or the table's file can't be read.
  public func table(for id: Int) throws -> CSTTable? {
    if let table = tables[id] {
      return table
    }

    guard let fileURL = try fileURL(for: id) else {
      return nil
    }

    let table = CSTTable(decodedTableText(try Data(contentsOf: fileURL)))
    tables[id] = table
    return table
  }

  private func loadText(
    for id: Int,
    key: some CustomStringConvertible,
    variables: [any CustomStringConvertible]
  ) throws -> String {
    try lookUpText(for: id, key: key, variables: variables) ?? missingMessage
  }

  private func lookUpText(
    for id: Int,
    key: some CustomStringConvertible,
    variables: [any CustomStringConvertible]
  ) throws -> String? {
    try resolvedValue(inTable: id, key: String(describing: key))
      .map { CST.format($0, with: variables) }
  }

  /// Returns a value, following at most one reference so that a cycle can't hang a lookup.
  private func resolvedValue(inTable id: Int, key: String) throws -> String? {
    guard let value = try table(for: id).flatMap({ Self.value(in: $0, key: key) }) else {
      return nil
    }

    guard let target = Self.referenceTarget(in: value) else {
      return value
    }

    let targetValue = try table(for: target.table).flatMap { Self.value(in: $0, key: target.key) }
    return targetValue.flatMap { Self.referenceTarget(in: $0) == nil ? $0 : nil }
  }

  /// Returns the value for a key or name, or for a position among the table's values, from 0.
  ///
  /// A position only reaches a value with no key of its own. Names can't collide with positions,
  /// because a number on the line above a value is its key.
  private static func value(in table: CSTTable, key: String) -> String? {
    if let value = table.value(forKey: key) {
      return value
    }

    guard let position = Int(key), String(position) == key,
      table.entries.indices.contains(position), table.entries[position].key == nil
    else {
      return nil
    }

    return table.entries[position].value
  }

  /// Reads a reference such as `<cst><cst_id>276</cst_id><string_id>1</string_id></cst>`, which
  /// starts with a control character.
  private static func referenceTarget(in value: String) -> (table: Int, key: String)? {
    guard value.hasPrefix("\u{2}<cst>"),
      let table = enclosedText(in: value, tag: "cst_id").flatMap({ Int($0) }),
      let key = enclosedText(in: value, tag: "string_id")
    else {
      return nil
    }

    return (table, key)
  }

  private static func enclosedText(in value: String, tag: String) -> String? {
    guard let open = value.range(of: "<\(tag)>"),
      let close = value.range(of: "</\(tag)>", range: open.upperBound..<value.endIndex)
    else {
      return nil
    }

    return String(value[open.upperBound..<close.lowerBound])
  }

  private func fileURL(for id: Int) throws -> URL? {
    for languageDirectory in searchDirectories {
      guard FileManager.default.fileExists(atPath: languageDirectory.path) else {
        continue
      }

      let files = try FileManager.default.contentsOfDirectory(
        at: languageDirectory,
        includingPropertiesForKeys: nil,
        options: [.skipsHiddenFiles]
      )

      if let fileURL =
        files
        .sorted(by: { $0.lastPathComponent < $1.lastPathComponent })
        .first(where: { fileURL in
          guard fileURL.pathExtension.caseInsensitiveCompare("cst") == .orderedSame else {
            return false
          }

          let filename = fileURL.deletingPathExtension().lastPathComponent
          guard filename.first == "_",
            let idEnd = filename.dropFirst().firstIndex(of: "_")
          else {
            return false
          }

          return filename[filename.index(after: filename.startIndex)..<idEnd] == String(id)
        })
      {
        return fileURL
      }
    }

    return nil
  }
}
