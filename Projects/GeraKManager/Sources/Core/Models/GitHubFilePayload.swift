import Foundation

struct GitHubFilePayload: Decodable {
    let content: String?
    let encoding: String
    let size: Int
    let sha: String

    func decodedText() throws -> String {
        guard encoding == "base64", let content else {
            throw GitHubAPIError.unsupportedFile
        }

        let compact = content.filter { !$0.isWhitespace }
        guard let data = Data(base64Encoded: String(compact)),
              let text = String(data: data, encoding: .utf8) else {
            throw GitHubAPIError.unsupportedFile
        }

        return text
    }
}
