let phrases = Phrases()

print(try phrases.text("title"))
print(try phrases.text("mail", 5))
print(try phrases.text("closing", "6:00"))
