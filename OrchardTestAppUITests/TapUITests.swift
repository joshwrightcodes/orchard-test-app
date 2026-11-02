import XCTest

/// Launches the app, taps the button once, and keeps a screenshot before and after the tap.
/// scripts/test.sh exports the screenshots, and the pipeline uploads them as artifacts.
final class TapUITests: XCTestCase {
  override func setUp() {
    continueAfterFailure = false
  }

  @MainActor
  func testTapAddsOne() {
    let app = XCUIApplication()
    app.launch()

    let label = app.staticTexts["tapCount"]
    XCTAssertTrue(label.waitForExistence(timeout: 30), "The tap count label did not appear.")
    XCTAssertEqual(label.label, "Taps: 0")
    keepScreenshot(of: app, named: "01-before-tap")

    app.buttons["tapButton"].tap()

    XCTAssertTrue(label.wait(for: \.label, toEqual: "Taps: 1", timeout: 10), "The label did not change to Taps: 1.")
    keepScreenshot(of: app, named: "02-after-tap")
  }

  @MainActor
  private func keepScreenshot(of app: XCUIApplication, named name: String) {
    let attachment = XCTAttachment(screenshot: app.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }
}
