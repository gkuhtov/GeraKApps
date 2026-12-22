import SwiftUI

struct RepositoryListView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        NavigationStack {
            List {
                if let user = model.currentUser {
                    Section {
                        HStack(spacing: 12) {
                            Image(systemName: "person.crop.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(user.name ?? user.login)
                                    .font(.headline)
                                Text("@\(user.login)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    } header: {
                        Text("Аккаунт")
                    }
                }

                Section {
                    if model.repositories.isEmpty && model.isLoading {
                        ProgressView("Загрузка репозиториев…")
                    } else if model.repositories.isEmpty {
                        ContentUnavailableView(
                            "Репозитории не найдены",
                            systemImage: "folder",
                            description: Text("Проверьте доступ токена к репозиториям.")
                        )
                    } else {
                        ForEach(model.repositories) { repository in
                            NavigationLink(value: repository) {
                                VStack(alignment: .leading, spacing: 5) {
                                    HStack {
                                        Text(repository.name)
                                            .font(.headline)
                                        Spacer()
                                        if repository.isPrivate {
                                            Image(systemName: "lock.fill")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    Text(repository.fullName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    HStack(spacing: 5) {
                                        Image(systemName: "arrow.triangle.branch")
                                        Text(repository.defaultBranch)
                                        if let date = repository.updatedAt {
                                            Spacer()
                                            Text(date, style: .relative)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    .font(.caption2)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                } header: {
                    Text("Репозитории · \(model.repositories.count)")
                }
            }
            .navigationTitle("GeraKManager")
            .navigationDestination(for: GitHubRepository.self) { repository in
                RepositoryDetailView(repository: repository)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            Task { await model.loadRepositories() }
                        } label: {
                            Label("Обновить", systemImage: "arrow.clockwise")
                        }
                        Button(role: .destructive) {
                            model.signOut()
                        } label: {
                            Label("Отключить GitHub", systemImage: "rectangle.portrait.and.arrow.right")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .refreshable {
                await model.loadRepositories()
            }
            .task {
                if model.repositories.isEmpty {
                    await model.loadRepositories()
                }
            }
        }
    }
}
