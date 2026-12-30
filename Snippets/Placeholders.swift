// Filling a value's placeholders, for Filling Placeholders.

// snippet.hide
import SwiftCST

// snippet.show
// snippet.fill
let greeting = "%s has %d new messages."
print(CST.format(greeting, with: ["Ross", 5]))
// Prints: Ross has 5 new messages.
// snippet.pad
print(CST.format("%d:%02d", with: [5, 7]))  // Prints: 5:07
print(CST.format("Lot %3d", with: [7]))  // Prints: Lot   7
print(CST.format("%.3d", with: [-7]))  // Prints: -007
// snippet.percent
print(CST.format("%d%% full", with: [80]))  // Prints: 80% full
print(CST.format("Sell % for $", with: [80]))  // Prints: Sell % for $
// snippet.missing
print(CST.format("%s and %s", with: ["Ross"]))  // Prints: Ross and %s
print(CST.format("Just %s", with: ["Ross", "Sam"]))  // Prints: Just Ross
// snippet.once
print(CST.format("%s says %s", with: ["%d", "hello"]))
// Prints: %d says hello
// snippet.end
