import SwiftUI

struct RepositoryDetailView: View {
    @EnvironmentObject private var model: AppModel
    let repository: GitHubRepository

    var body: some View {
        List {
            Section {
                LabeledContent("Ветка", value: repository.defaultBranch)
                LabeledContent("Тип", value: repository.isPrivate ? "Приватный" : "Публичный")
                if let description = repository.description, !description.isEmpty {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                if model.isLoading && model.contents.isEmpty {
                    ProgressView("Загрузка файлов…")
                } else if model.contents.isEmpty {
                    ContentUnavailableView(
                        "Папка пуста",
                        systemImage: "folder",
                        description: Text("В этой директории нет доступных элементов.")
                    )
                } else {
                    ForEach(model.contents) { item in
                        if item.isDirectory {
                            Button {
                                Task { await model.openDirectory(item) }
                            } label: {
                                Label(item.name, systemImage: "folder")
                                    .foregroundStyle(.primary)
                            }
                        } else if let url = item.htmlURL {
                            Link(destination: url) {
                                HStack(spacing: 12) {
                                    Image(systemName: "doc.text")
                                        .foregroundStyle(.secondary)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.name)
                                            .foregroundStyle(.primary)
                                        if let size = item.size {
                                            Text(ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file))
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        } else {
                            Label(item.name, systemImage: "doc")
                        }
                    }
                }
            } header: {
                HStack {
                    Text(model.currentPath.isEmpty ? "Файлы" : model.currentPath)
                    Spacer()
                    if !model.currentPath.isEmpty {
                        Button("Вверх") {
                            Task { await model.navigateUp() }
                        }
                        .textCase(nil)
                    }
                }
            }
        }
        .navigationTitle(model.currentPath.isEmpty ? repository.name : (model.currentPath as NSString).lastPathComponent)
        .navigationBarTitleDisplayMode(.inline)
        .refreshable {
            await model.refreshContents()
        }
        .task {
            await model.openRepository(repository)
        }
    }
}
