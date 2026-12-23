import XCTest

final class ShiduchUITests: XCTestCase {
    private var app = XCUIApplication()

    override func setUp() { continueAfterFailure = true }

    private func launch() {
        // הווים נקראים באפליקציה רק בתוך #if DEBUG
        app.launchEnvironment = ["UITEST_RESET": "1"]
        // מדלג על מדריך הפתיחה (@AppStorage("seenGuide"))
        app.launchArguments = ["-seenGuide", "YES"]
        app.launch()
    }

    private func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }

    private func audit(_ name: String) {
        shot(name)
        do {
            try app.performAccessibilityAudit { issue in
                print("AUDIT \(name): \(issue.compactDescription) | \(issue.element?.label ?? "-")")
                return true // מדווחים, לא מפילים
            }
        } catch { print("AUDIT \(name): failed to run \(error)") }
    }

    private func has(_ part: String, _ wait: TimeInterval = 20) -> Bool {
        app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", part)).firstMatch.waitForExistence(timeout: wait)
    }

    private func tap(_ label: String) {
        let button = app.buttons[label].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 15), "missing button \(label)")
        for _ in 0..<5 where !button.isHittable { app.swipeUp() }
        button.tap()
    }

    func testFirstRunGuide() {
        app.launchArguments = ["-seenGuide", "NO"]
        app.launch()
        audit("0-guide")
    }

    func testFillAndShare() {
        launch()
        audit("1-empty")
        tap("next")
        let field = app.textFields["field"].firstMatch.exists ? app.textFields["field"].firstMatch : app.textViews["field"].firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText("דנה")
        XCTAssertTrue(app.buttons["next"].isHittable)
        audit("2-keyboard")
        tap("עוד")
        tap("לכרטיס המוכן")
        XCTAssertTrue(app.buttons["shareImage"].waitForExistence(timeout: 15))
        audit("3-ready")
        tap("לבדיקה ראשונית")
        shot("4-discreet")
    }

    func testAllQuestionsOpen() {
        launch()
        for i in 0..<13 {
            tap("next")
            shot("q\(i)")
        }
        XCTAssertEqual(app.state, .runningForeground)
    }
}
