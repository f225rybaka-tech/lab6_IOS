import Foundation

@MainActor
final class AlbumViewModel: ObservableObject {
    @Published private(set) var state = LoadState<[Track]>.idle

    let album: Album
    private let service: SpotifyServicing

    init(album: Album, service: SpotifyServicing) {
        self.album = album
        self.service = service
    }

    func load() async {
        if case .loaded = state { return }
        state = .loading
        do {
            state = .loaded(try await service.tracks(albumID: album.id))
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
