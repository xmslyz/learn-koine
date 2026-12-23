import SwiftUI

struct LekcjaView: View {
    let lekcja: Lekcja
    let dane: Dane
    let magazyn: Magazyn
    @State private var przebieg: Przebieg
    @State private var nauczyciel: Nauczyciel
    @State private var pytam = false
    @Environment(\.dismiss) private var zamknij

    init(lekcja: Lekcja, dane: Dane, magazyn: Magazyn) {
        self.lekcja = lekcja; self.dane = dane; self.magazyn = magazyn
        _przebieg = State(initialValue: Przebieg(lekcja.kroki))
        _nauczyciel = State(initialValue: Nauczyciel(dane: dane, magazyn: magazyn, lekcja: lekcja))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Button("Zamknij", systemImage: "xmark") { zamknij() }
                    .labelStyle(.iconOnly).font(.title3).frame(width: 44, height: 44)
                ProgressView(value: przebieg.ulamek).accessibilityLabel("Postęp lekcji")
                Button("Zapytaj") { pytam = true }.frame(minHeight: 44)
            }
            .padding(.horizontal, 20)
            if let krok = przebieg.krok {
                KrokView(krok: krok, slowa: dane.slowa(lekcja.werset), karta: krok.slowo.flatMap { dane.karty[$0] }) { wynik in
                    if let wynik { magazyn.odpowiedz(lekcja: lekcja.id, krok: krok, dobrze: wynik) }
                    przebieg.dalej(dobrze: wynik ?? true)
                }
                .id(przebieg.indeks)
            } else {
                VStack(spacing: 24) {
                    Spacer()
                    Image(systemName: "checkmark.circle.fill").font(.system(size: 64)).foregroundStyle(.tint).accessibilityHidden(true)
                    Text("Lekcja skończona").font(.title.bold())
                    Spacer()
                    DuzyPrzycisk("Gotowe") { magazyn.ukoncz(lekcja.id); zamknij() }
                }
                .padding(20)
            }
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $pytam) { ZapytajView(nauczyciel: nauczyciel, krok: przebieg.krok) }
    }
}

/// Jeden krok lekcji. `dalej(nil)`: krok bez pytania; `true`/`false`: odpowiedź ucznia.
struct KrokView: View {
    let krok: Krok
    let slowa: [(nr: Int, slowo: Slowo)]
    let karta: KartaSlowa?
    let dalej: (Bool?) -> Void
    @State private var odslonieta = false
    @State private var wybor: Int?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) { tresc }.padding(20)
        }
        .safeAreaInset(edge: .bottom) { przyciski.padding(20).background(Color(.systemGroupedBackground)) }
    }

    @ViewBuilder private var tresc: some View {
        switch krok.typ {
        case .werset:
            Text(krok.tekst ?? "").font(.title3)
            Karta(wyrownanie: .center) { WersetView(slowa: slowa, wyroznione: Set(krok.nowe ?? [])) }
        case .slowo:
            if let karta { KartaSlowaView(karta: karta) }
        case .litera:
            Karta(wyrownanie: .center) {
                HStack(spacing: 32) { Greka(krok.mala ?? "", 96); Greka(krok.duza ?? "", 96).foregroundStyle(.secondary) }
                    .lineLimit(1).minimumScaleFactor(0.3)
                Text(krok.nazwa ?? "").font(.title.bold())
                Text(krok.dzwiek ?? "").font(.title3).multilineTextAlignment(.center)
            }
            Karta(wyrownanie: .center) {
                Greka(krok.przyklad ?? "", 44)
                Text(krok.przykladWymowa ?? "").font(.title3).foregroundStyle(.secondary)
            }
        case .tekst:
            Karta {
                Text(krok.tytul ?? "").font(.title2.bold())
                if let g = krok.greka { Greka(g, 38) }
                Text(krok.tekst ?? "").font(.title3)
                if let z = krok.zrodlo { Text("Źródło: \(z)").font(.footnote).foregroundStyle(.secondary) }
            }
        case .pytanie:
            pytanie
        }
    }

    @ViewBuilder private var pytanie: some View {
        Karta(wyrownanie: .center) {
            if krok.rodzaj == .zaznacz {
                WersetView(slowa: slowa, wyroznione: odslonieta ? Set(krok.dobre ?? []) : [],
                           dotkniecie: odslonieta ? nil : { wybor = $0; odslonieta = true })
            } else if let g = krok.greka { Greka(g, 44) }
            Text(krok.pytanie ?? "").font(.title2.weight(.semibold)).multilineTextAlignment(.center)
            if odslonieta, krok.rodzaj == .przypomnij {
                Text(krok.odpowiedz ?? "").font(.title.bold()).multilineTextAlignment(.center)
                Text(krok.dlaczego ?? "").multilineTextAlignment(.center)
            }
        }
        if krok.rodzaj == .wybor {
            ForEach(Array((krok.opcje ?? []).enumerated()), id: \.offset) { i, o in
                Button { wybor = i + 1; odslonieta = true } label: {
                    HStack {
                        Text(o).font(.title3)
                        Spacer()
                        if odslonieta, i + 1 == krok.dobra { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green).accessibilityLabel("dobra odpowiedź") }
                        else if odslonieta, i + 1 == wybor { Image(systemName: "xmark.circle.fill").foregroundStyle(.red).accessibilityLabel("Twoja odpowiedź, błędna") }
                    }
                    .padding(.horizontal, 20).frame(minHeight: 56)
                    .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
                }
                .buttonStyle(.plain).allowsHitTesting(!odslonieta).accessibilityIdentifier("opcja-\(i + 1)")
            }
        }
        if odslonieta, let dobrze {
            Label { Text(dobrze ? "Dobrze" : "Nie tym razem") } icon: {
                Image(systemName: dobrze ? "checkmark.circle.fill" : "xmark.circle.fill").foregroundStyle(dobrze ? .green : .red)
            }
            .font(.title3.bold())
            if !dobrze { Text(krok.dlaczego ?? "").font(.title3) }
        }
    }

    /// Przy „przypomnij” uczeń ocenia się sam, więc tu nil.
    private var dobrze: Bool? {
        switch krok.rodzaj {
        case .wybor: wybor == krok.dobra
        case .zaznacz: wybor.map { (krok.dobre ?? []).contains($0) }
        default: nil
        }
    }

    @ViewBuilder private var przyciski: some View {
        if krok.typ != .pytanie {
            DuzyPrzycisk("Dalej") { dalej(nil) }
        } else if krok.rodzaj == .przypomnij {
            if odslonieta {
                HStack(spacing: 12) {
                    DuzyPrzycisk("Jeszcze nie", glowny: false) { dalej(false) }
                    DuzyPrzycisk("Pamiętałem") { dalej(true) }
                }
            } else { DuzyPrzycisk("Pokaż odpowiedź") { odslonieta = true } }
        } else if let dobrze, odslonieta {
            DuzyPrzycisk("Dalej") { dalej(dobrze) }
        }
    }
}

struct KartaSlowaView: View {
    let karta: KartaSlowa
    private let kolory: [Color] = [.blue, .orange, .purple, .teal]

    var body: some View {
        Karta {
            Greka(karta.naglowek, 58)
            Text(karta.wymowa).font(.title3).foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(karta.budowa.enumerated()), id: \.offset) { i, c in
                    HStack(spacing: 12) {
                        Greka(c.czesc, 32).padding(.horizontal, 14).padding(.vertical, 4)
                            .background(kolory[i % kolory.count].opacity(0.22), in: .rect(cornerRadius: 12))
                        Text(c.opis)
                    }
                }
            }
            Text(karta.pochodzenie)
            Text(karta.znaczenie).font(.title.bold())
            Text("Źródło: \(karta.zrodlo)").font(.footnote).foregroundStyle(.secondary)
        }
        if let r = karta.rodzina, !r.isEmpty {
            Karta {
                Text("Rodzina").font(.headline)
                ForEach(r, id: \.slowo) { k in HStack(alignment: .firstTextBaseline) { Greka(k.slowo, 26); Text(k.znaczenie) } }
            }
        }
        if let p = karta.potomkowie, !p.isEmpty {
            Karta {
                Text("Żyje do dziś").font(.headline)
                ForEach(p, id: \.jezyk) { x in Text("\(Text(x.jezyk + ": ").foregroundStyle(.secondary))\(x.slowo)").font(.title3) }
            }
        }
        if let s = karta.skojarzenie {
            Karta { Text("Skojarzenie").font(.headline); Text(s) }
        }
    }
}
