import Foundation

let language = CommandLine.arguments.dropFirst().first ?? "english"
let phrases = Phrases(language: language)

for mistake in try phrases.mistakes() {
  FileHandle.standardError.write(Data("\(mistake)\n".utf8))
}

print(try phrases.text("title"))
print(try phrases.text("mail", 5))
print(try phrases.text("closing", "6:00"))
