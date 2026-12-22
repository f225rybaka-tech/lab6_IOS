import SwiftUI

@main
struct SpotifySearchApp: App {
    // Один сервіс на весь застосунок, щоб токен отримувався один раз
    private let service: SpotifyServicing = SpotifyService()

    // Налаштування та обране завантажуються одразу при старті
    @StateObject private var settings = SettingsViewModel()
    @StateObject private var favorites = FavoritesViewModel()

    var body: some Scene {
        WindowGroup {
            RootView(service: service)
                .environmentObject(settings)
                .environmentObject(favorites)
        }
    }
}
