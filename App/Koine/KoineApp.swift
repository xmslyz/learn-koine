import SwiftUI

@main
struct KoineApp: App {
    @State private var magazyn = Self.magazynStartowy()
    private let dane = Result { try Dane() }

    /// Testy ekranów pracują na pustym postępie w katalogu tymczasowym, nigdy na postępie ucznia.
    private static func magazynStartowy() -> Magazyn {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-czystyPostep") {
            let k = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
            try? FileManager.default.createDirectory(at: k, withIntermediateDirectories: true)
            return Magazyn(katalog: k)
        }
        #endif
        return Magazyn()
    }

    var body: some Scene {
        WindowGroup {
            switch dane {
            case .success(let d): DzisView(dane: d, magazyn: magazyn)
            case .failure(let e): ContentUnavailableView("Nie udało się wczytać lekcji", systemImage: "book.closed", description: Text(e.localizedDescription))
            }
        }
    }
}
