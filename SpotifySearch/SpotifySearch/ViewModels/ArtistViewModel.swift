import Foundation

@MainActor
final class ArtistViewModel: ObservableObject {
    @Published private(set) var state = LoadState<[Album]>.idle

    let artist: Artist
    private let service: SpotifyServicing

    init(artist: Artist, service: SpotifyServicing) {
        self.artist = artist
        self.service = service
    }

    func load() async {
        if case .loaded = state { return }
        state = .loading
        do {
            state = .loaded(try await service.albums(artistID: artist.id))
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
