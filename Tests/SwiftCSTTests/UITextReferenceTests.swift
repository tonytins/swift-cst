import Testing

@testable import SwiftCST

struct UITextReferenceTests {
  @Test(arguments: [
    "\u{2}<cst><cst_id>276</cst_id><string_id>ok button</string_id></cst>",
    "\u{2}<cst><cst_id>276</cst_id><string_id>ok button</string_id><string arg=\"1\">%s</string></cst>",
  ])
  func readsTheTableAndKey(value: String) throws {
    let reference = try #require(UITextReference(value))

    #expect(reference.table == 276)
    #expect(reference.key == "ok button")
  }

  @Test(arguments: [
    "", "Hello", "\u{2}", "\u{2}<cst>",
    "<cst><cst_id>276</cst_id><string_id>1</string_id></cst>",
    "\u{2}<cst><cst_id>front</cst_id><string_id>1</string_id></cst>",
    "\u{2}<cst><cst_id>99999999999999999999</cst_id><string_id>1</string_id></cst>",
    "\u{2}<cst><cst_id>276</cst_id></cst>",
    "\u{2}<cst></cst_id>276<cst_id><string_id>1</string_id></cst>",
  ])
  func leavesOtherTextAlone(value: String) {
    #expect(UITextReference(value) == nil)
  }
}
