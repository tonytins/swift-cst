// Finding what's wrong with a table, for When a Table Has Mistakes.

// snippet.hide
import SwiftCST

// snippet.show
// snippet.problems
let table = CSTTable(
  """
  title ^Post Office^
  mail ^You have %d new messages.
  stamps ^Stamps^
  title ^Parcels^
  """)

for problem in table.problems {
  switch problem {
  case .unclosedValue(let line):
    print("Line \(line): a caret is missing at the end of this value.")
  case .repeatedKey(let key, let line):
    print("Line \(line): there's already an entry called \(key).")
  }
}
// Prints: Line 2: a caret is missing at the end of this value.
// Prints: Line 4: there's already an entry called title.
// snippet.rest
print(table.value(forKey: "title") ?? "Missing")  // Prints: Post Office
print(table.value(forKey: "mail") ?? "Missing")  // Prints: Missing
print(table.value(forKey: "stamps") ?? "Missing")  // Prints: Stamps
// snippet.end
