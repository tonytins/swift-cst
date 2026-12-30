import SwiftCST

let table = CSTTable(
  """
  title ^Post Office^
  mail ^You have %d new messages.^
  closing ^We close at %s.^
  """)

print(table.value(forKey: "title") ?? "No title")
