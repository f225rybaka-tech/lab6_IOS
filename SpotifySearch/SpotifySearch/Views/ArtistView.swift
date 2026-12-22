import SwiftUI

struct ArtistView: View {
    @StateObject private var viewModel: ArtistViewModel

    init(artist: Artist, service: SpotifyServicing) {
        _viewModel = StateObject(wrappedValue: ArtistViewModel(artist: artist, service: service))
    }

    var body: some View {
        List {
            VStack(spacing: 8) {
                CoverImage(url: viewModel.artist.imageURL, size: 200)
                Text(viewModel.artist.name).font(.title2.bold())
                if let genres = viewModel.artist.genres, !genres.isEmpty {
                    Text(genres.joined(separator: ", "))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)

            Section("Альбоми та сингли") {
                StateView(state: viewModel.state, retry: reload) { albums in
                    if albums.isEmpty {
                        Text("Альбомів немає").foregroundStyle(.secondary)
                    }
                    ForEach(albums) { album in
                        NavigationLink(value: album) { AlbumRow(album: album) }
                    }
                }
            }
        }
        .navigationTitle(viewModel.artist.name)
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
    }

    private func reload() {
        Task { await viewModel.load() }
    }
}
