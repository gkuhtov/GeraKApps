import Combine
import Foundation

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var isAuthenticated = false
    @Published private(set) var isLoading = false
    @Published private(set) var currentUser: GitHubUser?
    @Published private(set) var repositories: [GitHubRepository] = []
    @Published private(set) var selectedRepository: GitHubRepository?
    @Published private(set) var contents: [GitHubContentItem] = []
    @Published private(set) var currentPath = ""
    @Published var errorMessage: String?

    private var api: GitHubAPIClient?

    func restoreSession() async {
        guard let token = KeychainStore.read() else { return }
        await connect(using: token, saveToken: false)
    }

    func signIn(token: String) async {
        let cleaned = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else {
            errorMessage = "Введите GitHub Personal Access Token."
            return
        }
        await connect(using: cleaned, saveToken: true)
    }

    private func connect(using token: String, saveToken: Bool) async {
        isLoading = true
        defer { isLoading = false }

        let client = GitHubAPIClient(token: token)

        do {
            let user = try await client.fetchCurrentUser()
            if saveToken {
                try KeychainStore.save(token)
            }

            api = client
            currentUser = user
            isAuthenticated = true
            await loadRepositories()
        } catch {
            if let apiError = error as? GitHubAPIError,
               case .unauthorized = apiError {
                KeychainStore.delete()
                isAuthenticated = false
                api = nil
            }
            errorMessage = error.localizedDescription
        }
    }

    func loadRepositories() async {
        guard let api else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            repositories = try await api.fetchRepositories()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func openRepository(_ repository: GitHubRepository) async {
        selectedRepository = repository
        currentPath = ""
        contents = []
        await loadContents()
    }

    func openDirectory(_ item: GitHubContentItem) async {
        guard item.isDirectory else { return }
        currentPath = item.path
        await loadContents()
    }

    func navigateUp() async {
        guard !currentPath.isEmpty else { return }
        currentPath = (currentPath as NSString).deletingLastPathComponent
        await loadContents()
    }

    func refreshContents() async {
        await loadContents()
    }

    func loadTextFile(_ item: GitHubContentItem, repository: GitHubRepository) async -> String? {
        guard let api else { return nil }
        isLoading = true
        defer { isLoading = false }

        do {
            return try await api.fetchTextFile(repository: repository, path: item.path)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    private func loadContents() async {
        guard let api, let repository = selectedRepository else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            contents = try await api.fetchContents(
                repository: repository,
                path: currentPath
            )
            contents.sort {
                if $0.isDirectory != $1.isDirectory {
                    return $0.isDirectory && !$1.isDirectory
                }
                return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signOut() {
        KeychainStore.delete()
        api = nil
        currentUser = nil
        repositories = []
        selectedRepository = nil
        contents = []
        currentPath = ""
        isAuthenticated = false
    }
}
