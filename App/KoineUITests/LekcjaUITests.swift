import XCTest

/// Przechodzi przykładową lekcję od „Zacznij” do końca, z jednym błędem po drodze, i zapisuje zrzuty.
final class LekcjaUITests: XCTestCase {
    @MainActor func testCalaLekcja() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        try XCTSkipUnless(app.staticTexts["Dziś poznasz słowo, z którego jest „monarchia”."].waitForExistence(timeout: 10), "To nie jest lekcja przykładowa")
        func zrzut(_ n: String) {
            let a = XCTAttachment(screenshot: app.screenshot()); a.name = n; a.lifetime = .keepAlways; add(a)
        }
        func dotknij(_ n: String) {
            let b = app.buttons[n].firstMatch
            XCTAssertTrue(b.waitForExistence(timeout: 5), n); b.tap()
        }
        zrzut("1-dzis"); dotknij("Zacznij")
        XCTAssertTrue(app.buttons["Dalej"].waitForExistence(timeout: 5)); zrzut("2-werset"); dotknij("Dalej")
        XCTAssertTrue(app.staticTexts["ἡ ἀρχή"].waitForExistence(timeout: 5)); zrzut("3-slowo"); dotknij("Dalej")
        dotknij("Pokaż odpowiedź"); XCTAssertTrue(app.buttons["Pamiętałem"].waitForExistence(timeout: 5)); zrzut("4-przypomnij"); dotknij("Pamiętałem")
        dotknij("ἀρχῇ"); zrzut("5-zaznacz"); dotknij("Dalej")
        dotknij("arka"); XCTAssertTrue(app.staticTexts["Nie tym razem"].waitForExistence(timeout: 5)); zrzut("6-blad"); dotknij("Dalej")
        dotknij("Dalej")
        dotknij("archeologia"); XCTAssertTrue(app.staticTexts["Dobrze"].waitForExistence(timeout: 5)); dotknij("Dalej")
        XCTAssertTrue(app.staticTexts["Lekcja skończona"].waitForExistence(timeout: 5)); dotknij("Gotowe")
        XCTAssertTrue(app.staticTexts["Wszystko na dziś zrobione"].waitForExistence(timeout: 5)); zrzut("7-koniec")
    }
}
