// Reading a table and filling a value, for Getting Started.

// snippet.whole
import SwiftCST

let table = CSTTable(
  """
  // The post office's text.
  title ^Post Office^
  mail ^You have %d new messages.^
  """)

if let title = table.value(forKey: "title") {
  print(title)  // Prints: Post Office
}

if let mail = table.value(forKey: "mail") {
  print(CST.format(mail, with: [5]))  // Prints: You have 5 new messages.
}

print(table.value(forKey: "parcels") ?? "No parcels")  // Prints: No parcels
// snippet.end
