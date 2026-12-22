import SwiftUI

struct FavoritesView: View {
    let service: SpotifyServicing

    @EnvironmentObject private var favorites: FavoritesViewModel

    var body: some View {
        NavigationStack {
            Group {
                if favorites.albums.isEmpty {
                    Text("Тут поки порожньо. Натисніть ♡ на сторінці альбому.")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding()
                } else {
                    List {
                        ForEach(favorites.albums) { album in
                            NavigationLink(value: album) { AlbumRow(album: album) }
                        }
                        .onDelete(perform: favorites.remove)   // свайп для видалення
                    }
                }
            }
            .navigationTitle("Обране")
            .navigationDestination(for: Album.self) { album in
                AlbumView(album: album, service: service)
            }
            .alert("Помилка", isPresented: hasError) {
                Button("Гаразд", role: .cancel) {}
            } message: {
                Text(favorites.errorMessage ?? "")
            }
        }
    }

    private var hasError: Binding<Bool> {
        Binding(get: { favorites.errorMessage != nil },
                set: { if !$0 { favorites.errorMessage = nil } })
    }
}
