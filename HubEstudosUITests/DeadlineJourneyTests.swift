import XCTest

final class DeadlineJourneyTests: XCTestCase {
    @MainActor
    func testRegisterSubjectAndDeadlineThenComplete() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-memoryStore"]
        app.launch()

        XCTAssertTrue(app.staticTexts["Nenhum prazo"].waitForExistence(timeout: 10))
        app.buttons["Disciplinas"].tap()
        let name = app.textFields["subject-name"]
        name.tap()
        name.typeText("Redes\n")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        app.buttons["add-deadline"].firstMatch.tap()
        let title = app.textFields["deadline-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        app.buttons["save-deadline"].tap()
        XCTAssertTrue(app.staticTexts["Informe o título."].waitForExistence(timeout: 5))

        title.tap()
        title.typeText("Apresentação")
        app.buttons["deadline-subject"].firstMatch.tap()
        app.buttons["Redes"].tap()
        app.buttons["save-deadline"].tap()

        let card = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Apresentação'")).firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        try app.performAccessibilityAudit(for: [.hitRegion, .sufficientElementDescription, .trait])

        card.swipeRight()
        let complete = app.buttons["Concluir"]
        if complete.waitForExistence(timeout: 2) { complete.tap() }
        XCTAssertTrue(app.staticTexts["Nenhum prazo aberto"].waitForExistence(timeout: 5))

        XCTAssertTrue(app.buttons["done-header"].waitForExistence(timeout: 5))
        app.buttons["done-header"].tap()
        let reopen = app.buttons["Reabrir Apresentação"]
        XCTAssertTrue(reopen.waitForExistence(timeout: 5))
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "concluidas"
        shot.lifetime = .keepAlways
        add(shot)
        try app.performAccessibilityAudit(for: [.hitRegion, .sufficientElementDescription, .trait])
        reopen.tap()
        XCTAssertTrue(card.waitForExistence(timeout: 5))
    }
}
