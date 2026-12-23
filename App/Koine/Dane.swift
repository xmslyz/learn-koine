import Foundation

// Dane tylko do odczytu; budują je skrypty w narzedzia/. Format: docs/format-lekcji.md

struct Slowo: Decodable {
    let t: String
    let po: String
    let lemat: String
    let morf: String
}

struct Werset: Decodable {
    let r: Int, w: Int
    let slowa: [Slowo]
}

struct Miejsce: Decodable {
    let r: Int, w: Int
    var od: Int?, `do`: Int?
}

struct Krok: Decodable {
    enum Typ: String, Decodable { case werset, slowo, litera, tekst, pytanie }
    enum Rodzaj: String, Decodable { case przypomnij, wybor, zaznacz, gramatyka, ciekawostka }
    let typ: Typ
    var id: String?
    var rodzaj: Rodzaj?
    var tekst: String?, tytul: String?, greka: String?, zrodlo: String?
    var nowe: [Int]?
    var slowo: String?
    var mala: String?, duza: String?, nazwa: String?, dzwiek: String?, przyklad: String?, przykladWymowa: String?
    var pytanie: String?, odpowiedz: String?, dlaczego: String?
    var opcje: [String]?, dobra: Int?, dobre: [Int]?
}

struct Lekcja: Decodable, Identifiable {
    let id: String
    let zapowiedz: String
    let werset: Miejsce
    let kroki: [Krok]
}

struct KartaSlowa: Decodable {
    struct Czesc: Decodable { let czesc: String, opis: String }
    struct Krewny: Decodable { let slowo: String, znaczenie: String }
    struct Potomek: Decodable { let jezyk: String, slowo: String }
    let id: String, lemat: String, naglowek: String, wymowa: String, znaczenie: String
    let budowa: [Czesc]
    let pochodzenie: String, zrodlo: String
    var rodzina: [Krewny]?, potomkowie: [Potomek]?, skojarzenie: String?
}

struct Dane {
    private struct PlikJana: Decodable { let wersety: [Werset] }
    private struct PlikLekcji: Decodable { let lekcje: [Lekcja]; let slowa: [KartaSlowa] }

    let wersety: [Werset]
    let lekcje: [Lekcja]
    let karty: [String: KartaSlowa]

    init(bundle: Bundle = .main) throws {
        func plik<T: Decodable>(_ nazwa: String, _ typ: T.Type) throws -> T {
            guard let url = bundle.url(forResource: nazwa, withExtension: "json") else { throw CocoaError(.fileNoSuchFile) }
            return try JSONDecoder().decode(typ, from: Data(contentsOf: url))
        }
        wersety = try plik("jan", PlikJana.self).wersety
        let l = try plik("lekcje", PlikLekcji.self)
        lekcje = l.lekcje
        karty = Dictionary(uniqueKeysWithValues: l.slowa.map { ($0.id, $0) })
    }

    /// Słowa wersetu lekcji z numerami od 1, jak w plikach lekcji.
    func slowa(_ m: Miejsce) -> [(nr: Int, slowo: Slowo)] {
        guard let w = wersety.first(where: { $0.r == m.r && $0.w == m.w }) else { return [] }
        let zakres = (m.od ?? 1)...(m.do ?? w.slowa.count)
        return w.slowa.enumerated().map { ($0.offset + 1, $0.element) }.filter { zakres.contains($0.nr) }
    }
}
