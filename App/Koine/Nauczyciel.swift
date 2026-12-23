import ClaudeForFoundationModels
import Foundation
import FoundationModels
import Observation

/// To, co nauczyciel wie o uczniu i lekcji. Formy greckie idą z danych, nie z pamięci modelu.
enum Kontekst {
    static func instrukcje(dane: Dane, postep: Postep, lekcja: Lekcja?) -> String {
        let zrobione = Set(postep.ukonczone.map(\.lekcja))
        let kroki = dane.lekcje.filter { zrobione.contains($0.id) }.flatMap(\.kroki)
        let litery = kroki.compactMap(\.mala).joined(separator: " ")
        let slowa = Set(kroki.compactMap(\.slowo)).compactMap { dane.karty[$0] }.map { "\($0.lemat) (\($0.znaczenie))" }.sorted().joined(separator: ", ")
        var s = """
        Jesteś nauczycielem greki koine. Odpowiadasz jednemu uczniowi w jego aplikacji na telefonie.
        Uczeń: polski ksiądz, zna hiszpański, greki uczy się od zera, także alfabetu. Cel: czytać Ewangelię Jana po grecku.

        Jak odpowiadać:
        - Po polsku, na „ty”, najwyżej 5 krótkich zdań. Najpierw odpowiedź na to, o co pyta. Zwykły tekst, bez nagłówków, tabel i list.
        - Przy każdym greckim słowie podaj wymowę erazmiańską polskimi literami (η = długie „e”, υ = „ü”; jota podpisana niema).
        - Termin gramatyczny objaśnij przy pierwszym użyciu polskim przykładem. Pomagaj pochodzeniem słowa i słowami polskimi lub hiszpańskimi z tego samego rdzenia.
        - Przypadek, czas i formę podstawową słów z wersetu bierz z danych poniżej. Etymologię podawaj tylko, gdy jest pewna; inaczej napisz „pochodzenie niepewne”. Nie zmyślaj źródeł. Gdy czegoś nie wiesz, powiedz to.
        - Wykład wiary: katolicki.

        Litery już poznane: \(litery.isEmpty ? "α μ η ν λ ο γ ς" : litery)
        Słowa już poznane: \(slowa.isEmpty ? "ἀμήν, λόγος" : slowa)
        """
        if let lekcja {
            s += "\n\nDzisiejszy werset, J \(lekcja.werset.r),\(lekcja.werset.w) (słowo: forma podstawowa, opis formy z MACULA):\n"
            s += dane.slowa(lekcja.werset).map { "\($0.slowo.t): \($0.slowo.lemat), \($0.slowo.morf)" }.joined(separator: "\n")
        }
        return s
    }

    /// Dopisek do pytania ucznia: na czym właśnie patrzy.
    static func krok(_ k: Krok?) -> String {
        guard let k else { return "" }
        let tresc = [k.tytul, k.tekst, k.greka, k.mala, k.nazwa, k.przyklad, k.slowo, k.pytanie].compactMap { $0 }.joined(separator: " | ")
        let uwaga = k.typ == .pytanie ? " To pytanie sprawdzające: naprowadź, ale nie zdradzaj odpowiedzi, chyba że uczeń wprost o nią prosi." : ""
        return "[Uczeń ma teraz na ekranie: \(tresc).\(uwaga)]\n"
    }
}

@MainActor @Observable
final class Nauczyciel: Identifiable {
    struct Wiadomosc: Identifiable { let id = UUID(); let odUcznia: Bool; var tekst: String }

    /// Identyfikator aplikacji w Claude Console. Nie jest tajny: działa tylko z podpisaną aplikacją na prawdziwym telefonie.
    private static let clientID = "clid_01KPq4Wb6uwFRHaL6Qkf9LRX"

    private(set) var rozmowa: [Wiadomosc] = []
    private(set) var pisze = false
    private(set) var blad: String?
    private let magazyn: Magazyn
    private let lekcja: String?
    private let sesja: LanguageModelSession

    init(dane: Dane, magazyn: Magazyn, lekcja: Lekcja?) {
        self.magazyn = magazyn
        self.lekcja = lekcja?.id
        let model = ClaudeLanguageModel(name: .opus5_6, auth: .appAttest(clientID: Self.clientID), fixedEffort: .medium, fallbacks: .serverDefault)
        sesja = LanguageModelSession(model: model, instructions: Kontekst.instrukcje(dane: dane, postep: magazyn.postep, lekcja: lekcja))
    }

    /// Zwraca false, gdy odpowiedź nie doszła; wtedy pytanie wraca do pola.
    func zapytaj(_ pytanie: String, krok: Krok?) async -> Bool {
        guard !pisze else { return false }
        pisze = true; blad = nil
        defer { pisze = false }
        let start = rozmowa.count
        rozmowa.append(.init(odUcznia: true, tekst: pytanie))
        do {
            var odpowiedz = ""
            for try await czesc in strumien(Kontekst.krok(krok) + pytanie) {
                odpowiedz = czesc
                if rozmowa.count == start + 1 { rozmowa.append(.init(odUcznia: false, tekst: czesc)) }
                else { rozmowa[start + 1].tekst = czesc }
            }
            guard !odpowiedz.isEmpty else { throw URLError(.badServerResponse) }
            magazyn.zapiszPytanie(lekcja: lekcja, pytanie: pytanie, odpowiedz: odpowiedz)
            return true
        } catch {
            rozmowa.removeSubrange(start...)
            blad = Self.opis(error)
            return false
        }
    }

    private func strumien(_ tekst: String) -> AsyncThrowingStream<String, Error> {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-probnyNauczyciel") {
            return AsyncThrowingStream { $0.yield("To **próbna** odpowiedź do sprawdzenia wyglądu: ἀρχή (arche) znaczy „początek”."); $0.finish() }
        }
        #endif
        let sesja = sesja
        return AsyncThrowingStream { c in
            let zadanie = Task {
                do {
                    for try await s in sesja.streamResponse(to: tekst) { c.yield(s.content) }
                    c.finish()
                } catch { c.finish(throwing: error) }
            }
            c.onTermination = { _ in zadanie.cancel() }
        }
    }

    static func opis(_ error: Error) -> String {
        switch error {
        case ClaudeError.attestationUnsupported: return "Pytania działają tylko na prawdziwym telefonie, nie w symulatorze."
        case ClaudeError.attestationFailed: return "Nie udało się potwierdzić aplikacji w Claude. Sprawdź internet i spróbuj jeszcze raz."
        case let e as URLError where [.notConnectedToInternet, .networkConnectionLost, .dataNotAllowed].contains(e.code): return "Brak internetu. Lekcja działa dalej, a zapytać możesz później."
        default: return "Nauczyciel teraz nie odpowiada. Spróbuj za chwilę.\n(\(error.localizedDescription))"
        }
    }
}
