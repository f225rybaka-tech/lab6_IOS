import SwiftUI

@main
struct SpotifySearchApp: App {
    // Один сервіс на весь застосунок, щоб токен отримувався один раз
    private let service: SpotifyServicing = SpotifyService()

    var body: some Scene {
        WindowGroup {
            SearchView(service: service)
        }
    }
}
