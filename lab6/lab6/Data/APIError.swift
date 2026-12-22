import Foundation

enum APIError: LocalizedError {
    case missingKeys
    case invalidURL
    case invalidResponse
    case authorizationFailed(Int)
    case tooManyRequests
    case server(Int)

    var errorDescription: String? {
        switch self {
        case .missingKeys:
            return "Заповніть clientID та clientSecret у файлі Secrets.swift."
        case .invalidURL:
            return "Неправильна адреса запиту."
        case .invalidResponse:
            return "Сервер повернув незрозумілу відповідь."
        case .authorizationFailed(let code):
            return "Не вдалося авторизуватися (код \(code)). Перевірте ключі."
        case .tooManyRequests:
            return "Забагато запитів. Спробуйте трохи пізніше."
        case .server(let code):
            return "Помилка сервера (код \(code))."
        }
    }
}
