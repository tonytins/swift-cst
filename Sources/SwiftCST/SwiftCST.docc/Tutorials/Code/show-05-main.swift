import SwiftCST

let table = CSTTable(
  """
  title ^Post Office^
  mail ^You have %d new messages.^
  closing ^We close at %s.^
  """)

func text(_ key: String, _ variables: any CustomStringConvertible...) -> String {
  guard let value = table.value(forKey: key) else { return "[\(key)]" }
  return CST.format(value, with: variables)
}

print(text("title"))
print(text("mail", 5))
print(text("closing", "6:00"))
