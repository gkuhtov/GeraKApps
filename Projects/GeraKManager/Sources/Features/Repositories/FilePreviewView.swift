import SwiftUI

struct FilePreviewView: View {
    @EnvironmentObject private var model: AppModel
    let repository: GitHubRepository
    let item: GitHubContentItem

    @State private var content: String?
    @State private var didLoad = false

    var body: some View {
        Group {
            if let content {
                ScrollView {
                    Text(content)
                        .font(.system(.footnote, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                        .padding()
                }
            } else if model.isLoading {
                ProgressView("Загрузка файла…")
            } else {
                ContentUnavailableView(
                    "Предпросмотр недоступен",
                    systemImage: "doc.text",
                    description: Text("Файл может быть бинарным или превышать ограничения GitHub Contents API.")
                )
            }
        }
        .navigationTitle(item.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let url = item.htmlURL {
                ToolbarItem(placement: .topBarTrailing) {
                    Link(destination: url) {
                        Image(systemName: "arrow.up.right.square")
                    }
                    .accessibilityLabel("Открыть на GitHub")
                }
            }
        }
        .task {
            guard !didLoad else { return }
            didLoad = true
            content = await model.loadTextFile(item, repository: repository)
        }
    }
}
