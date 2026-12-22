import Foundation

enum GitHubAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case forbidden(String)
    case notFound
    case rateLimited
    case unsupportedFile
    case server(String)
    case decoding(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Не удалось сформировать адрес запроса."
        case .invalidResponse:
            return "GitHub вернул некорректный ответ."
        case .unauthorized:
            return "GitHub отклонил токен. Проверьте его и разрешения."
        case .forbidden(let message):
            return message.isEmpty ? "Недостаточно разрешений GitHub." : message
        case .notFound:
            return "Ресурс не найден или недоступен этому аккаунту."
        case .rateLimited:
            return "Превышен лимит запросов GitHub. Попробуйте позже."
        case .unsupportedFile:
            return "Файл не является доступным UTF-8 текстом или превышает лимит GitHub Contents API."
        case .server(let message):
            return message
        case .decoding(let message):
            return "Не удалось обработать ответ GitHub: \(message)"
        }
    }
}
