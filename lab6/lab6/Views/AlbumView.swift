import SwiftUI

struct AlbumView: View {
    @StateObject private var viewModel: AlbumViewModel
    @EnvironmentObject private var favorites: FavoritesViewModel

    init(album: Album, service: SpotifyServicing) {
        _viewModel = StateObject(wrappedValue: AlbumViewModel(album: album, service: service))
    }

    var body: some View {
        List {
            header

            Section("Треки") {
                StateView(state: viewModel.state, retry: reload) { tracks in
                    ForEach(tracks) { track in
                        HStack {
                            Text("\(track.trackNumber)")
                                .foregroundStyle(.secondary)
                                .frame(width: 32, alignment: .leading)
                            Text(track.name)
                            Spacer()
                            Text(track.duration)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(viewModel.album.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button {
                favorites.toggle(viewModel.album)
            } label: {
                Image(systemName: favorites.contains(viewModel.album) ? "heart.fill" : "heart")
            }
        }
        .task { await viewModel.load() }
    }

    private var header: some View {
        VStack(spacing: 8) {
            CoverImage(url: viewModel.album.imageURL, size: 220)
            Text(viewModel.album.name)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
            Text(viewModel.album.artistNames)
            Text("Рік: \(viewModel.album.year)")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func reload() {
        Task { await viewModel.load() }
    }
}
