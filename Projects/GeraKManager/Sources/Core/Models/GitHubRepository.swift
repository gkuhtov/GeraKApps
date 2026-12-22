import Foundation

struct GitHubRepository: Decodable, Identifiable, Hashable {
    let id: Int64
    let name: String
    let fullName: String
    let isPrivate: Bool
    let defaultBranch: String
    let description: String?
    let updatedAt: Date?

    var owner: String {
        fullName.split(separator: "/").first.map(String.init) ?? ""
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case fullName = "full_name"
        case isPrivate = "private"
        case defaultBranch = "default_branch"
        case description
        case updatedAt = "updated_at"
    }
}
