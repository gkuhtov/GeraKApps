import SwiftUI

struct SignInView: View {
    @EnvironmentObject private var model: AppModel
    @State private var token = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                Spacer()

                Image(systemName: "chevron.left.forwardslash.chevron.right")
                    .font(.system(size: 42, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.tint)

                VStack(spacing: 8) {
                    Text("GeraKManager")
                        .font(.largeTitle.bold())
                    Text("Управление GitHub и GeraKStore")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("GitHub Personal Access Token")
                        .font(.headline)

                    SecureField("github_pat_…", text: $token)
                        .textContentType(.password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(14)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))

                    Text("Для первого подключения достаточно разрешений Metadata (read) и Contents (read).")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Button {
                    Task { await model.signIn(token: token) }
                } label: {
                    HStack {
                        if model.isLoading {
                            ProgressView().tint(.white)
                        }
                        Text("Подключить GitHub")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .disabled(model.isLoading || token.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Text("Токен хранится в Keychain этого устройства и не отправляется на сторонний сервер.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Spacer()
            }
            .padding(24)
            .navigationBarHidden(true)
        }
    }
}
