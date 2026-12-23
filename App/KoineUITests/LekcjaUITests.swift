import XCTest

/// Przechodzi pierwszą lekcję od „Zacznij” do końca, jakakolwiek jest, i zapisuje zrzut każdego nowego ekranu.
final class LekcjaUITests: XCTestCase {
    @MainActor func testCalaLekcja() {
        continueAfterFailure = false
        let app = XCUIApplication(); app.launchArguments = ["-czystyPostep"]; app.launch()
        var nr = 0
        func zrzut() {
            nr += 1
            let a = XCTAttachment(screenshot: app.screenshot()); a.name = String(format: "k%02d", nr); a.lifetime = .keepAlways; add(a)
        }
        XCTAssertTrue(app.buttons["Zacznij"].waitForExistence(timeout: 10)); zrzut(); app.buttons["Zacznij"].tap()
        XCTAssertTrue(app.buttons["Zamknij"].waitForExistence(timeout: 5))
        for proba in 0..<150 {
            if app.staticTexts["Lekcja skończona"].exists { break }
            if app.buttons["Dalej"].exists { zrzut(); app.buttons["Dalej"].tap(); continue }
            if app.buttons["Pokaż odpowiedź"].exists { app.buttons["Pokaż odpowiedź"].tap(); continue }
            if app.buttons["Pamiętałem"].exists { zrzut(); app.buttons["Pamiętałem"].tap(); continue }
            // Zły wybór wraca na końcu lekcji, więc za każdym razem próbujemy innej odpowiedzi.
            let opcje = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'opcja-' OR identifier BEGINSWITH 'slowo-'")).allElementsBoundByIndex
            if !opcje.isEmpty { opcje[proba % opcje.count].tap() }
        }
        XCTAssertTrue(app.staticTexts["Lekcja skończona"].exists); app.buttons["Gotowe"].tap()
        XCTAssertTrue(app.buttons["Zacznij"].waitForExistence(timeout: 5) || app.buttons["Powtórz ostatnią"].exists); zrzut()
    }
}
