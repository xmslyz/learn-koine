import Foundation
import Testing
@testable import Koine

@MainActor struct KoineTests {
    func katalog() throws -> URL {
        let k = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: k, withIntermediateDirectories: true)
        return k
    }

    @Test func daneSieWczytuja() throws {
        let d = try Dane()
        #expect(d.wersety.reduce(0) { $0 + $1.slowa.count } == 15625)
        #expect(!d.lekcje.isEmpty)
        for l in d.lekcje {
            #expect(!d.slowa(l.werset).isEmpty)
            for k in l.kroki { if let s = k.slowo { #expect(d.karty[s] != nil) } }
        }
    }

    @Test func pytaniePoBledzieWraca() throws {
        let p = Przebieg(try Dane().lekcje[0].kroki)
        let ile = p.kolejka.count
        while p.krok?.typ != .pytanie { p.dalej() }
        let id = p.krok?.id
        p.dalej(dobrze: false)
        #expect(p.kolejka.count == ile + 1)
        #expect(p.kolejka.last?.id == id)
    }

    @Test func postepPrzezywaPonowneUruchomienie() throws {
        let k = try katalog(), lekcje = try Dane().lekcje
        let m = Magazyn(katalog: k)
        #expect(m.nastepna(z: lekcje)?.id == lekcje[0].id)
        m.odpowiedz(lekcja: lekcje[0].id, krok: lekcje[0].kroki.first { $0.typ == .pytanie }!, dobrze: true)
        m.ukoncz(lekcje[0].id)
        let n = Magazyn(katalog: k)
        #expect(n.postep.odpowiedzi.count == 1)
        #expect(n.nastepna(z: lekcje)?.id != lekcje[0].id)
    }

    @Test func uszkodzonyPlikNieKasujePostepu() throws {
        let k = try katalog()
        let m = Magazyn(katalog: k)
        m.ukoncz("a"); m.ukoncz("b")
        try Data("zepsute".utf8).write(to: k.appending(path: "postep.json"))
        let n = Magazyn(katalog: k)
        #expect(n.postep.ukonczone.map(\.lekcja) == ["a"])
        #expect(n.blad != nil)
        let pliki = try FileManager.default.contentsOfDirectory(atPath: k.path)
        #expect(pliki.contains { $0.hasPrefix("postep-uszkodzony") })
    }

    /// Plik w wersji 1, zapisany na stałe. Każda przyszła wersja musi go odczytać.
    @Test func staryPostepWersja1() throws {
        let json = #"{"wersja":1,"ukonczone":[{"lekcja":"000-przyklad","data":"2026-12-23T18:00:00Z"}],"odpowiedzi":[{"lekcja":"000-przyklad","pytanie":"p1","slowo":"arche","dobrze":false,"data":"2026-12-23T18:00:00Z"}]}"#
        let p = try Magazyn.odczytaj(Data(json.utf8))
        #expect(p.ukonczone.first?.lekcja == "000-przyklad")
        #expect(p.odpowiedzi.first?.slowo == "arche")
        #expect(p.pytania == nil)
    }

    @Test func pytanieDoNauczycielaZostajeWPostepie() throws {
        let k = try katalog()
        Magazyn(katalog: k).zapiszPytanie(lekcja: "a", pytanie: "Co to?", odpowiedz: "To.")
        #expect(Magazyn(katalog: k).postep.pytania?.first?.pytanie == "Co to?")
    }

    @Test func nauczycielDostajeFormyZDanych() throws {
        let d = try Dane(), l = d.lekcje[0]
        let opis = Kontekst.instrukcje(dane: d, postep: Postep(), lekcja: l)
        for (_, s) in d.slowa(l.werset) { #expect(opis.contains("\(s.t): \(s.lemat), \(s.morf)")) }
        #expect(Kontekst.krok(l.kroki.first { $0.typ == .pytanie }).contains("nie zdradzaj"))
    }
}
