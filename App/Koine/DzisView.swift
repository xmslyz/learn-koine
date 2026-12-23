import SwiftUI

struct DzisView: View {
    let dane: Dane
    let magazyn: Magazyn
    @State private var otwarta: Lekcja?
    @State private var pytam: Nauczyciel?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let blad = magazyn.blad {
                        Label(blad, systemImage: "exclamationmark.triangle").font(.callout)
                    }
                    if let l = magazyn.nastepna(z: dane.lekcje) {
                        Karta(wyrownanie: .center) {
                            WersetView(slowa: dane.slowa(l.werset))
                            Text(verbatim: "J \(l.werset.r),\(l.werset.w)").foregroundStyle(.secondary)
                        }
                        Text(l.zapowiedz).font(.title2.weight(.semibold))
                        DuzyPrzycisk("Zacznij") { otwarta = l }
                    } else {
                        Karta {
                            Text("Wszystko na dziś zrobione").font(.title2.bold())
                            Text("Następna lekcja pojawi się, gdy przygotuje ją nauczyciel.").foregroundStyle(.secondary)
                        }
                        if let l = dane.lekcje.last { DuzyPrzycisk("Powtórz ostatnią", glowny: false) { otwarta = l } }
                    }
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dziś")
            .toolbar {
                Button("Zapytaj") { pytam = Nauczyciel(dane: dane, magazyn: magazyn, lekcja: nil) }
            }
            .sheet(item: $pytam) { ZapytajView(nauczyciel: $0, krok: nil) }
        }
        .fullScreenCover(item: $otwarta) { LekcjaView(lekcja: $0, dane: dane, magazyn: magazyn) }
    }
}
