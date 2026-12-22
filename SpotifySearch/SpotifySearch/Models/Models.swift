import Foundation

// MARK: - Моделі відповідей Spotify API

struct SpotifyImage: Decodable, Hashable {
    let url: URL
}

struct Artist: Decodable, Identifiable, Hashable {
    let id: String
    let name: String
    let images: [SpotifyImage]?   // немає у виконавців всередині альбому
    let genres: [String]?

    var imageURL: URL? { images?.first?.url }
}

struct Album: Decodable, Identifiable, Hashable {
    let id: String
    let name: String
    let artists: [Artist]
    let images: [SpotifyImage]?
    let releaseDate: String?
    let totalTracks: Int?

    var imageURL: URL? { images?.first?.url }
    var artistNames: String { artists.map(\.name).joined(separator: ", ") }
    var year: String { releaseDate.map { String($0.prefix(4)) } ?? "—" }
}

struct Track: Decodable, Identifiable, Hashable {
    let id: String
    let name: String
    let trackNumber: Int
    let durationMs: Int

    // Тривалість у форматі хв:сек
    var duration: String {
        let seconds = durationMs / 1000
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

// Spotify повертає списки всередині поля "items"
struct Page<Item: Decodable>: Decodable {
    let items: [Item]
}

struct AlbumDetails: Decodable {
    let tracks: Page<Track>
}

struct SearchResponse: Decodable {
    let albums: Page<Album>?
    let artists: Page<Artist>?
}

struct TokenResponse: Decodable {
    let accessToken: String
    let expiresIn: Int
}
