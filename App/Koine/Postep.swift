import Foundation
import Observation

/// Zapis postępu. Każda odpowiedź zostaje w dzienniku, więc powtórki da się zawsze przeliczyć od nowa.
struct Postep: Codable, Equatable {
    struct Ukonczona: Codable, Equatable { var lekcja: String; var data: Date }
    struct Odpowiedz: Codable, Equatable {
        var lekcja: String, pytanie: String
        var slowo: String?
        var dobrze: Bool
        var data: Date
    }
    struct Pytanie: Codable, Equatable {
        var lekcja: String?
        var pytanie: String, odpowiedz: String
        var data: Date
    }
    var wersja = 1
    var ukonczone: [Ukonczona] = []
    var odpowiedzi: [Odpowiedz] = []
    /// Pytania do nauczyciela. Opcjonalne, bo pierwsze pliki ich nie miały.
    var pytania: [Pytanie]?
}

@MainActor @Observable
final class Magazyn {
    private(set) var postep = Postep()
    private(set) var blad: String?
    private let plik: URL
    private var kopia: URL { plik.deletingLastPathComponent().appending(path: "postep-kopia.json") }

    init(katalog: URL = .documentsDirectory) {
        plik = katalog.appending(path: "postep.json")
        wczytaj()
    }

    static func odczytaj(_ dane: Data) throws -> Postep {
        let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601
        return try d.decode(Postep.self, from: dane)
    }

    private func wczytaj() {
        let fm = FileManager.default
        guard fm.fileExists(atPath: plik.path) || fm.fileExists(atPath: kopia.path) else { return }
        if let p = try? Self.odczytaj(Data(contentsOf: plik)) { postep = p; return }
        // Uszkodzonego pliku nie kasujemy: odkładamy go na bok i bierzemy kopię.
        try? fm.moveItem(at: plik, to: plik.deletingLastPathComponent().appending(path: "postep-uszkodzony-\(Int(Date().timeIntervalSince1970)).json"))
        if let p = try? Self.odczytaj(Data(contentsOf: kopia)) {
            postep = p
            blad = "Plik postępu był uszkodzony. Wczytałem ostatnią kopię."
        } else {
            blad = "Nie udało się odczytać postępu. Stary plik został zachowany."
        }
    }

    func odpowiedz(lekcja: String, krok: Krok, dobrze: Bool) {
        postep.odpowiedzi.append(.init(lekcja: lekcja, pytanie: krok.id ?? "", slowo: krok.slowo, dobrze: dobrze, data: .now))
        zapisz()
    }

    func zapiszPytanie(lekcja: String?, pytanie: String, odpowiedz: String) {
        postep.pytania = (postep.pytania ?? []) + [.init(lekcja: lekcja, pytanie: pytanie, odpowiedz: odpowiedz, data: .now)]
        zapisz()
    }

    func ukoncz(_ lekcja: String) {
        postep.ukonczone.append(.init(lekcja: lekcja, data: .now))
        zapisz()
    }

    func nastepna(z lekcje: [Lekcja]) -> Lekcja? {
        let zrobione = Set(postep.ukonczone.map(\.lekcja))
        return lekcje.first { !zrobione.contains($0.id) }
    }

    private func zapisz() {
        do {
            let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601; e.outputFormatting = [.prettyPrinted, .sortedKeys]
            let dane = try e.encode(postep)
            if let stary = try? Data(contentsOf: plik) { try stary.write(to: kopia, options: .atomic) }
            try dane.write(to: plik, options: .atomic)
        } catch {
            blad = "Nie udało się zapisać postępu: \(error.localizedDescription)"
        }
    }
}
