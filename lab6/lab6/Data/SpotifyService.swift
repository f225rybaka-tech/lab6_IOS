import Foundation

// MARK: - Прошарок даних

protocol SpotifyServicing: Sendable {
    func searchAlbums(_ query: String) async throws -> [Album]
    func searchArtists(_ query: String) async throws -> [Artist]
    func tracks(albumID: String) async throws -> [Track]
    func albums(artistID: String) async throws -> [Album]
}

// actor захищає токен від одночасного доступу з кількох задач
actor SpotifyService: SpotifyServicing {
    private let session: URLSession
    private var token: String?
    private var tokenExpiry = Date.distantPast

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()

    init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: Запити

    func searchAlbums(_ query: String) async throws -> [Album] {
        let response: SearchResponse = try await get("search", query: [
            "q": query, "type": "album", "limit": "10"
        ])
        return response.albums?.items ?? []
    }

    func searchArtists(_ query: String) async throws -> [Artist] {
        let response: SearchResponse = try await get("search", query: [
            "q": query, "type": "artist", "limit": "10"
        ])
        return response.artists?.items ?? []
    }

    func tracks(albumID: String) async throws -> [Track] {
        let details: AlbumDetails = try await get("albums/\(albumID)")
        return details.tracks.items
    }

    func albums(artistID: String) async throws -> [Album] {
        let page: Page<Album> = try await get("artists/\(artistID)/albums", query: [
            "include_groups": "album,single", "limit": "10"
        ])
        return page.items
    }

    // MARK: Допоміжні методи

    private func get<T: Decodable>(_ path: String, query: [String: String] = [:]) async throws -> T {
        var components = URLComponents(string: "https://api.spotify.com/v1/\(path)")
        if !query.isEmpty {
            components?.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        guard let url = components?.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(try await accessToken())", forHTTPHeaderField: "Authorization")
        return try await send(request)
    }

    // Client Credentials: застосунок отримує токен без входу користувача
    private func accessToken() async throws -> String {
        if let token, Date() < tokenExpiry { return token }

        guard !Secrets.clientID.isEmpty, !Secrets.clientSecret.isEmpty else {
            throw APIError.missingKeys
        }
        guard let url = URL(string: "https://accounts.spotify.com/api/token") else {
            throw APIError.invalidURL
        }

        let credentials = Data("\(Secrets.clientID):\(Secrets.clientSecret)".utf8).base64EncodedString()
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Basic \(credentials)", forHTTPHeaderField: "Authorization")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = Data("grant_type=client_credentials".utf8)

        let response: TokenResponse = try await send(request, isAuthorization: true)
        token = response.accessToken
        // Оновлюємо токен на хвилину раніше, ніж він закінчиться
        tokenExpiry = Date().addingTimeInterval(TimeInterval(response.expiresIn - 60))
        return response.accessToken
    }

    private func send<T: Decodable>(_ request: URLRequest, isAuthorization: Bool = false) async throws -> T {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }

        switch http.statusCode {
        case 200..<300:
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw APIError.invalidResponse
            }
        case 429:
            throw APIError.tooManyRequests
        case let code where isAuthorization || code == 401 || code == 403:
            token = nil
            throw APIError.authorizationFailed(code)
        default:
            throw APIError.server(http.statusCode)
        }
    }
}
