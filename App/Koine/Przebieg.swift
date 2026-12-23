import Observation

/// Kolejność kroków w lekcji. Pytanie z błędną odpowiedzią wraca na końcu.
@MainActor @Observable
final class Przebieg {
    private(set) var kolejka: [Krok]
    private(set) var indeks = 0
    init(_ kroki: [Krok]) { kolejka = kroki }

    var krok: Krok? { indeks < kolejka.count ? kolejka[indeks] : nil }
    var ulamek: Double { kolejka.isEmpty ? 1 : Double(indeks) / Double(kolejka.count) }

    func dalej(dobrze: Bool = true) {
        guard let krok else { return }
        if !dobrze { kolejka.append(krok) }
        indeks += 1
    }
}
