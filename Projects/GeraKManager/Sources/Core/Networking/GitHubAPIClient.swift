import Foundation

struct GitHubAPIClient {
    private let token: String
    private let session: URLSession

    init(token: String, session: URLSession = .shared) {
        self.token = token
        self.session = session
    }

    func fetchCurrentUser() async throws -> GitHubUser {
        try await get("/user")
    }

    func fetchRepositories() async throws -> [GitHubRepository] {
        try await get(
            "/user/repos",
            query: [
                URLQueryItem(name: "per_page", value: "100"),
                URLQueryItem(name: "sort", value: "updated"),
                URLQueryItem(name: "direction", value: "desc"),
                URLQueryItem(name: "affiliation", value: "owner,collaborator,organization_member")
            ]
        )
    }

    func fetchContents(
        repository: GitHubRepository,
        path: String = ""
    ) async throws -> [GitHubContentItem] {
        let endpoint = contentsEndpoint(repository: repository, path: path)
        return try await get(
            endpoint,
            query: [URLQueryItem(name: "ref", value: repository.defaultBranch)]
        )
    }

    func fetchTextFile(
        repository: GitHubRepository,
        path: String
    ) async throws -> String {
        let payload: GitHubFilePayload = try await get(
            contentsEndpoint(repository: repository, path: path),
            query: [URLQueryItem(name: "ref", value: repository.defaultBranch)]
        )
        return try payload.decodedText()
    }

    private func contentsEndpoint(
        repository: GitHubRepository,
        path: String
    ) -> String {
        let encodedPath = path
            .split(separator: "/")
            .map {
                String($0).addingPercentEncoding(
                    withAllowedCharacters: .urlPathAllowed.subtracting(CharacterSet(charactersIn: "/"))
                ) ?? String($0)
            }
            .joined(separator: "/")

        return "/repos/\(repository.owner)/\(repository.name)/contents"
            + (encodedPath.isEmpty ? "" : "/\(encodedPath)")
    }

    private func get<T: Decodable>(
        _ path: String,
        query: [URLQueryItem] = []
    ) async throws -> T {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.github.com"
        components.path = path
        components.queryItems = query.isEmpty ? nil : query

        guard let url = components.url else {
            throw GitHubAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 30
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("2022-11-28", forHTTPHeaderField: "X-GitHub-Api-Version")
        request.setValue("GeraKManager-iOS", forHTTPHeaderField: "User-Agent")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await session.data(for: request)

        guard let response = response as? HTTPURLResponse else {
            throw GitHubAPIError.invalidResponse
        }

        guard (200..<300).contains(response.statusCode) else {
            let payload = try? JSONDecoder().decode(GitHubErrorPayload.self, from: data)
            let message = payload?.message ?? "HTTP \(response.statusCode)"

            switch response.statusCode {
            case 401:
                throw GitHubAPIError.unauthorized
            case 403:
                if response.value(forHTTPHeaderField: "X-RateLimit-Remaining") == "0" {
                    throw GitHubAPIError.rateLimited
                }
                throw GitHubAPIError.forbidden(message)
            case 404:
                throw GitHubAPIError.notFound
            default:
                throw GitHubAPIError.server(message)
            }
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw GitHubAPIError.decoding(error.localizedDescription)
        }
    }
}

private struct GitHubErrorPayload: Decodable {
    let message: String?
}
