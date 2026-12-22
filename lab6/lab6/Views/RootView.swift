import SwiftUI

enum AppTab {
    case search, favorites, settings
}

// Головний екран з вкладками. Тут застосовуються налаштування вигляду
struct RootView: View {
    let service: SpotifyServicing

    @EnvironmentObject private var settings: SettingsViewModel
    @State private var tab = AppTab.search

    var body: some View {
        TabView(selection: $tab) {
            SearchView(service: service)
                .tabItem { Label("Пошук", systemImage: "magnifyingglass") }
                .tag(AppTab.search)

            FavoritesView(service: service)
                .tabItem { Label("Обране", systemImage: "heart") }
                .tag(AppTab.favorites)

            SettingsView()
                .tabItem { Label("Налаштування", systemImage: "gearshape") }
                .tag(AppTab.settings)
        }
        .tint(settings.accent.color)
        .dynamicTypeSize(settings.textSize.dynamicTypeSize)
        .preferredColorScheme(settings.theme.colorScheme)
    }
}
