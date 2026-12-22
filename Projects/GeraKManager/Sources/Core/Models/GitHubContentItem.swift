import Foundation

struct GitHubContentItem: Decodable, Identifiable, Hashable {
    let name: String
    let path: String
    let sha: String
    let size: Int?
    let type: String
    let htmlURL: URL?
    let downloadURL: URL?

    var id: String { path }
    var isDirectory: Bool { type == "dir" }

    enum CodingKeys: String, CodingKey {
        case name
        case path
        case sha
        case size
        case type
        case htmlURL = "html_url"
        case downloadURL = "download_url"
    }
}
