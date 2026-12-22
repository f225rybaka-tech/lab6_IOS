import Foundation

enum SearchType: String, CaseIterable, Identifiable {
    case albums = "Альбоми"
    case artists = "Виконавці"

    var id: Self { self }
}

enum SearchResult {
    case albums([Album])
    case artists([Artist])

    var isEmpty: Bool {
        switch self {
        case .albums(let items): return items.isEmpty
        case .artists(let items): return items.isEmpty
        }
    }
}

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query = ""
    @Published var type = SearchType.albums
    @Published private(set) var state = LoadState<SearchResult>.idle

    private let service: SpotifyServicing
    private var searchTask: Task<Void, Never>?

    init(service: SpotifyServicing) {
        self.service = service
    }

    func search() {
        searchTask?.cancel()   // попередній пошук уже не потрібен

        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            state = .idle
            return
        }

        state = .loading
        let type = type
        searchTask = Task {
            do {
                let result: SearchResult
                switch type {
                case .albums: result = .albums(try await service.searchAlbums(text))
                case .artists: result = .artists(try await service.searchArtists(text))
                }
                guard !Task.isCancelled else { return }
                state = .loaded(result)
            } catch {
                guard !Task.isCancelled else { return }
                state = .failed(error.localizedDescription)
            }
        }
    }
}
