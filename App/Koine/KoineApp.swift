import SwiftUI

@main
struct KoineApp: App {
    @State private var magazyn = Magazyn()
    private let dane = Result { try Dane() }

    var body: some Scene {
        WindowGroup {
            switch dane {
            case .success(let d): DzisView(dane: d, magazyn: magazyn)
            case .failure(let e): ContentUnavailableView("Nie udało się wczytać lekcji", systemImage: "book.closed", description: Text(e.localizedDescription))
            }
        }
    }
}
