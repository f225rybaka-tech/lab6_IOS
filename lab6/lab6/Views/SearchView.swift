import SwiftUI

struct SearchView: View {
    @StateObject private var viewModel: SearchViewModel
    private let service: SpotifyServicing

    init(service: SpotifyServicing) {
        self.service = service
        _viewModel = StateObject(wrappedValue: SearchViewModel(service: service))
    }

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Тип пошуку", selection: $viewModel.type) {
                    ForEach(SearchType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                StateView(state: viewModel.state, retry: viewModel.search) { result in
                    results(result)
                }
                .frame(maxHeight: .infinity)
            }
            .navigationTitle("Пошук музики")
            .searchable(text: $viewModel.query,
                        placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "Назва альбому або виконавця")
            .onSubmit(of: .search) { viewModel.search() }
            .onChange(of: viewModel.type) { viewModel.search() }
            .navigationDestination(for: Album.self) { album in
                AlbumView(album: album, service: service)
            }
            .navigationDestination(for: Artist.self) { artist in
                ArtistView(artist: artist, service: service)
            }
        }
    }

    @ViewBuilder
    private func results(_ result: SearchResult) -> some View {
        if result.isEmpty {
            Text("Нічого не знайдено").foregroundStyle(.secondary)
        } else {
            List {
                switch result {
                case .albums(let albums):
                    ForEach(albums) { album in
                        NavigationLink(value: album) { AlbumRow(album: album) }
                    }
                case .artists(let artists):
                    ForEach(artists) { artist in
                        NavigationLink(value: artist) {
                            HStack(spacing: 12) {
                                CoverImage(url: artist.imageURL, size: 56)
                                Text(artist.name).font(.headline)
                            }
                        }
                    }
                }
            }
            .listStyle(.plain)
        }
    }
}
