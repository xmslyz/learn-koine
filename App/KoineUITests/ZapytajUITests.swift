import XCTest

final class ZapytajUITests: XCTestCase {
    @MainActor private func zapytaj(_ argumenty: [String], oczekuj: String, zrzut: String) {
        continueAfterFailure = false
        let app = XCUIApplication(); app.launchArguments = argumenty + ["-czystyPostep"]; app.launch()
        XCTAssertTrue(app.buttons["Zapytaj"].waitForExistence(timeout: 10))
        app.buttons["Zapytaj"].firstMatch.tap()
        let pole = app.descendants(matching: .any).matching(identifier: "pytanie").firstMatch
        XCTAssertTrue(pole.waitForExistence(timeout: 5)); pole.tap(); pole.typeText("Co znaczy arche?")
        app.buttons["Wyślij"].tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", oczekuj)).firstMatch.waitForExistence(timeout: 20))
        let a = XCTAttachment(screenshot: app.screenshot()); a.name = zrzut; a.lifetime = .keepAlways; add(a)
    }
    @MainActor func testOdpowiedz() { zapytaj(["-probnyNauczyciel"], oczekuj: "odpowiedź do sprawdzenia", zrzut: "8-odpowiedz") }
    #if targetEnvironment(simulator)
    @MainActor func testSymulatorMowiDlaczegoNieDziala() { zapytaj([], oczekuj: "tylko na prawdziwym telefonie", zrzut: "9-symulator") }
    #endif
}
