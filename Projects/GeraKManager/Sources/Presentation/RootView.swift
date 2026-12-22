import SwiftUI

struct RootView: View {
    @StateObject private var model = AppModel()

    var body: some View {
        Group {
            if model.isAuthenticated {
                RepositoryListView()
            } else {
                SignInView()
            }
        }
        .environmentObject(model)
        .task {
            await model.restoreSession()
        }
        .alert(
            "Не удалось выполнить операцию",
            isPresented: Binding(
                get: { model.errorMessage != nil },
                set: { if !$0 { model.errorMessage = nil } }
            )
        ) {
            Button("Понятно", role: .cancel) {
                model.errorMessage = nil
            }
        } message: {
            Text(model.errorMessage ?? "")
        }
    }
}
