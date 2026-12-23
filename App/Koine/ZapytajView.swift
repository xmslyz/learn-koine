import SwiftUI

struct ZapytajView: View {
    let nauczyciel: Nauczyciel
    let krok: Krok?
    @State private var tekst = ""
    @FocusState private var pisanie: Bool
    @Environment(\.dismiss) private var zamknij

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if nauczyciel.rozmowa.isEmpty, nauczyciel.blad == nil {
                        Text("O co chcesz zapytać?").font(.title2.weight(.semibold))
                    }
                    ForEach(nauczyciel.rozmowa) { w in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(w.odUcznia ? "Ty" : "Nauczyciel").font(.subheadline.bold()).foregroundStyle(.secondary)
                            Text(sformatowany(w.tekst)).font(.title3).textSelection(.enabled)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(w.odUcznia ? Color(.tertiarySystemFill) : Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
                    }
                    if nauczyciel.pisze, nauczyciel.rozmowa.last?.odUcznia == true { ProgressView("Nauczyciel myśli…") }
                    if let blad = nauczyciel.blad { Label(blad, systemImage: "exclamationmark.triangle") }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }
            .defaultScrollAnchor(nauczyciel.rozmowa.isEmpty ? .top : .bottom)
            .background(Color(.systemGroupedBackground))
            .safeAreaInset(edge: .bottom) {
                HStack(alignment: .bottom, spacing: 10) {
                    TextField("Napisz pytanie", text: $tekst, axis: .vertical)
                        .lineLimit(1...5).font(.title3).focused($pisanie)
                        .accessibilityLabel("Pytanie do nauczyciela").accessibilityIdentifier("pytanie")
                        .padding(12).background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
                    Button("Wyślij", systemImage: "arrow.up.circle.fill", action: wyslij)
                        .labelStyle(.iconOnly).font(.system(size: 36)).frame(width: 48, height: 48)
                        .disabled(nauczyciel.pisze || czysty.isEmpty)
                }
                .padding(16).background(Color(.systemGroupedBackground))
            }
            .navigationTitle("Zapytaj").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Zamknij") { zamknij() } } }
            .onAppear { pisanie = true }
        }
    }

    private var czysty: String { tekst.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func wyslij() {
        let pytanie = czysty
        tekst = ""
        Task { if await !nauczyciel.zapytaj(pytanie, krok: krok), tekst.isEmpty { tekst = pytanie } }
    }

    private func sformatowany(_ s: String) -> AttributedString {
        (try? AttributedString(markdown: s, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(s)
    }
}
