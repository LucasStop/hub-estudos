import XCTest

/// Fictitious decks. The fixture replaces the system file picker, which XCUITest cannot drive.
final class CardsJourneyTests: XCTestCase {
    @MainActor
    private func launch(_ json: String) throws -> XCUIApplication {
        continueAfterFailure = false
        let file = FileManager.default.temporaryDirectory.appending(path: "baralho-redes.json")
        try Data(json.utf8).write(to: file)
        let app = XCUIApplication()
        app.launchArguments = ["-memoryStore", "-importFile", file.path]
        app.launch()
        app.tabBars.buttons["Cartões"].tap()
        XCTAssertTrue(app.staticTexts["Nenhum cartão"].waitForExistence(timeout: 10))
        return app
    }

    @MainActor
    private func shoot(_ name: String) {
        // Lets the transition finish before the capture.
        Thread.sleep(forTimeInterval: 1)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    private func audit(_ app: XCUIApplication) throws {
        try app.performAccessibilityAudit(for: [.hitRegion, .sufficientElementDescription, .trait])
    }

    @MainActor
    private func askToDeleteTheSubject(_ app: XCUIApplication) {
        app.buttons["Disciplinas"].tap()
        app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Redes'")).firstMatch.swipeLeft()
        app.buttons["Excluir"].tap()
    }

    /// Two cards, the first answered "Errei": it returns after the second one.
    @MainActor
    private func studyWithOneRepeat(_ app: XCUIApplication) throws {
        let reveal = app.buttons["Mostrar resposta"]
        XCTAssertTrue(reveal.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["1 de 2 · restam 2"].exists)
        shoot("t07-frente")
        try audit(app)
        reveal.tap()
        XCTAssertTrue(app.staticTexts["A camada 3, de rede."].waitForExistence(timeout: 5))
        shoot("t07-verso")
        try audit(app)
        // "Errei" brings the card back after the other one.
        app.buttons["Errei"].tap()
        reveal.tap()
        app.buttons["Bom"].tap()
        XCTAssertTrue(app.staticTexts["2 de 2 · restam 1"].waitForExistence(timeout: 5))
        reveal.tap()
        app.buttons["Bom"].tap()

        XCTAssertTrue(app.staticTexts["Sessão concluída"].waitForExistence(timeout: 5))
        shoot("t08-fim")
        app.buttons["Concluir"].tap()
        XCTAssertTrue(app.staticTexts["Nada para hoje. Próxima revisão: amanhã."].waitForExistence(timeout: 5))
        shoot("t06-nada-para-hoje")
    }

    @MainActor
    func testImportStudyAndDeleteTheSubject() throws {
        let app = try launch("""
        {"formatVersion":1,"decks":[{"subject":"Redes","cards":[
        {"id":"redes-1","front":"Qual camada do modelo OSI faz o roteamento?","back":"A camada 3, de rede."},
        {"id":"redes-2","front":"Qual porta o HTTPS usa?","back":"A porta 443."}]}]}
        """)
        shoot("t06-vazio")
        try audit(app)
        app.buttons["Importar arquivo"].tap()
        XCTAssertTrue(app.staticTexts["Importação concluída"].waitForExistence(timeout: 5))
        shoot("t09-resultado")
        app.buttons["Concluir"].tap()

        let deck = app.buttons.matching(NSPredicate(format: "label CONTAINS '2 para hoje'")).firstMatch
        XCTAssertTrue(deck.waitForExistence(timeout: 5))
        shoot("t06-baralhos")
        try audit(app)
        deck.tap()

        try studyWithOneRepeat(app)

        app.tabBars.buttons["Prazos"].tap()
        askToDeleteTheSubject(app)
        XCTAssertTrue(app.buttons["Excluir disciplina e 2 cartões"].waitForExistence(timeout: 5))
        shoot("t11-excluir-so-cartoes")
        // Tapping outside closes the dialog without deleting.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8)).tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()

        app.buttons["add-deadline"].firstMatch.tap()
        let title = app.textFields["deadline-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        title.tap()
        title.typeText("Lista 4")
        app.buttons["deadline-subject"].firstMatch.tap()
        app.buttons["Redes"].tap()
        app.buttons["save-deadline"].tap()

        askToDeleteTheSubject(app)
        let confirm = app.buttons["Excluir disciplina e tudo"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        shoot("t11-excluir")
        confirm.tap()
        app.tabBars.buttons["Cartões"].tap()
        XCTAssertTrue(app.staticTexts["Nenhum cartão"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testRefusedFileShowsTheReasonAndChangesNothing() throws {
        let app = try launch("""
        {"formatVersion":1,"decks":[{"subject":"Redes","cards":[
        {"id":"redes-osi-003","front":"f","back":"v"},{"id":"redes-osi-003","front":"f","back":"v"}]}]}
        """)
        app.buttons["Importar arquivo"].tap()
        let message = app.staticTexts["ID repetido: redes-osi-003. Nada foi alterado."]
        XCTAssertTrue(message.waitForExistence(timeout: 5))
        shoot("t10-erro")
        app.buttons["OK"].tap()
        XCTAssertTrue(app.staticTexts["Nenhum cartão"].exists)
    }
}
