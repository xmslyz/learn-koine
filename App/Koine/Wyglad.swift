import SwiftUI

extension Font {
    static func greka(_ rozmiar: CGFloat) -> Font { .system(size: rozmiar, design: .serif) }
}

struct Greka: View {
    let tekst: String
    @ScaledMetric var rozmiar: CGFloat
    init(_ tekst: String, _ rozmiar: CGFloat) { self.tekst = tekst; _rozmiar = ScaledMetric(wrappedValue: rozmiar) }
    var body: some View {
        Text(tekst).font(.greka(rozmiar)).environment(\.locale, Locale(identifier: "el"))
    }
}

struct Karta<Tresc: View>: View {
    var wyrownanie: HorizontalAlignment = .leading
    @ViewBuilder let tresc: Tresc
    var body: some View {
        VStack(alignment: wyrownanie, spacing: 14) { tresc }
            .frame(maxWidth: .infinity, alignment: wyrownanie == .leading ? .leading : .center)
            .padding(22)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 20))
    }
}

struct DuzyPrzycisk: View {
    let tytul: String
    var glowny = true
    let akcja: () -> Void
    init(_ tytul: String, glowny: Bool = true, akcja: @escaping () -> Void) { self.tytul = tytul; self.glowny = glowny; self.akcja = akcja }
    var body: some View {
        Button(action: akcja) {
            Text(tytul).font(.title3.bold()).frame(maxWidth: .infinity, minHeight: 56)
                .foregroundStyle(glowny ? Color.white : Color.primary)
                .background(glowny ? Color(red: 0.04, green: 0.34, blue: 0.72) : Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
                .overlay { if !glowny { RoundedRectangle(cornerRadius: 16).stroke(.secondary, lineWidth: 1.5) } }
        }
        .buttonStyle(.plain)
    }
}

/// Układa słowa wiersz po wierszu, jak tekst.
struct Wiersze: Layout {
    var odstep: CGFloat = 10
    private func uloz(_ szer: CGFloat, _ s: Subviews) -> (CGSize, [CGPoint]) {
        var wiersze: [[(Int, CGSize)]] = [[]], x: CGFloat = 0
        for i in s.indices {
            let r = s[i].sizeThatFits(.unspecified)
            if x > 0, x + r.width > szer { wiersze.append([]); x = 0 }
            wiersze[wiersze.count - 1].append((i, r)); x += r.width + odstep
        }
        var p = [CGPoint](repeating: .zero, count: s.count), y: CGFloat = 0
        for w in wiersze {
            let suma = w.reduce(-odstep) { $0 + $1.1.width + odstep }
            var x = max(0, (szer - suma) / 2)
            for (i, r) in w { p[i] = CGPoint(x: x, y: y); x += r.width + odstep }
            y += (w.map(\.1.height).max() ?? 0) + 6
        }
        return (CGSize(width: szer, height: max(0, y - 6)), p)
    }
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        uloz(proposal.width ?? 320, subviews).0
    }
    func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (i, p) in uloz(b.width, subviews).1.enumerated() {
            subviews[i].place(at: CGPoint(x: b.minX + p.x, y: b.minY + p.y), proposal: .unspecified)
        }
    }
}

struct WersetView: View {
    let slowa: [(nr: Int, slowo: Slowo)]
    var wyroznione: Set<Int> = []
    var dotkniecie: ((Int) -> Void)?
    var body: some View {
        Wiersze {
            ForEach(slowa, id: \.nr) { nr, s in
                let napis = Greka(s.t + s.po, 38)
                    .fontWeight(wyroznione.contains(nr) ? .bold : .regular)
                    .overlay(alignment: .bottom) {
                        if wyroznione.contains(nr) { Rectangle().fill(.tint).frame(height: 4).offset(y: 3) }
                    }
                    .padding(.vertical, 5)
                if let dotkniecie {
                    Button { dotkniecie(nr) } label: { napis }.buttonStyle(.plain).accessibilityIdentifier("slowo-\(nr)")
                } else { napis }
            }
        }
    }
}
