import Foundation

@MainActor
final class FavoritesViewModel: ObservableObject {
    @Published private(set) var albums: [Album] = []
    @Published var errorMessage: String?

    private let storage: FavoritesStorage

    init(storage: FavoritesStorage = FavoritesStorage()) {
        self.storage = storage
        load()
    }

    func contains(_ album: Album) -> Bool {
        albums.contains { $0.id == album.id }
    }

    // Додає альбом в обране або прибирає його
    func toggle(_ album: Album) {
        if contains(album) {
            albums.removeAll { $0.id == album.id }
        } else {
            albums.insert(album, at: 0)
        }
        save()
    }

    func remove(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            albums.remove(at: index)
        }
        save()
    }

    private func load() {
        do {
            albums = try storage.load()
        } catch {
            errorMessage = "Не вдалося прочитати файл обраного."
        }
    }

    private func save() {
        do {
            try storage.save(albums)
        } catch {
            errorMessage = "Не вдалося зберегти обране."
        }
    }
}
