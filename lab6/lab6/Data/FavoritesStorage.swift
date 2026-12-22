import Foundation

// Збереження обраних альбомів у файл Documents/favorites.json
struct FavoritesStorage {
    private let fileURL: URL

    init(fileName: String = "favorites.json") {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        fileURL = documents.appendingPathComponent(fileName)
    }

    func load() throws -> [Album] {
        // При першому запуску файлу ще немає
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode([Album].self, from: data)
    }

    func save(_ albums: [Album]) throws {
        let data = try JSONEncoder().encode(albums)
        try data.write(to: fileURL, options: .atomic)
    }
}
