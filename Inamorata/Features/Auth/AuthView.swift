import SwiftUI

private enum AuthMode: String, CaseIterable, Identifiable {
    case signIn
    case signUp

    var id: String { rawValue }

    var title: String {
        switch self {
        case .signIn: return "Giriş Yap"
        case .signUp: return "Üye Ol"
        }
    }

    var actionTitle: String {
        switch self {
        case .signIn: return "Giriş Yap"
        case .signUp: return "Hesap Oluştur"
        }
    }
}

struct AuthView: View {
    @Environment(AppModel.self) private var app

    @State private var mode: AuthMode = .signIn
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
            ScreenBackground(showPattern: true)

            ScrollView {
                VStack(spacing: 0) {
                    header
                        .padding(.top, 36)

                    modePicker
                        .padding(.top, 34)

                    form
                        .padding(.top, 26)

                    footer
                        .padding(.top, 26)
                        .padding(.bottom, 28)
                }
                .padding(.horizontal, Theme.Space.page)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .sensoryFeedback(.error, trigger: errorMessage) { _, newValue in
            !newValue.isEmpty
        }
    }

    // MARK: - Parçalar

    private var header: some View {
        VStack(spacing: 18) {
            HStack(spacing: 12) {
                BrandMark(size: 42)
                Wordmark(height: 22)
            }

            VStack(spacing: 12) {
                OverlineLabel(text: "Atelier Inamorata")

                Text("Karanlıkta parlayan\nbir gardırop.")
                    .font(.display(33, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)

                Text("Küratörlü parçalar, artırılmış gerçeklikle\nevinizin içinde.")
                    .font(.sans(13))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
        }
    }

    private var modePicker: some View {
        HStack(spacing: 26) {
            ForEach(AuthMode.allCases) { item in
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        mode = item
                        errorMessage = ""
                    }
                } label: {
                    VStack(spacing: 7) {
                        Text(item.title)
                            .font(.sans(14, weight: mode == item ? .semibold : .regular))
                            .foregroundStyle(mode == item ? Theme.textPrimary : Theme.textTertiary)

                        Rectangle()
                            .fill(mode == item ? Theme.champagne : .clear)
                            .frame(height: 1.5)
                    }
                    .fixedSize()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var form: some View {
        VStack(spacing: 16) {
            if mode == .signUp {
                InamorataField(
                    label: "Ad Soyad",
                    placeholder: "Adınız ve soyadınız",
                    symbol: "person",
                    text: $name,
                    contentType: .name,
                    autocapitalization: .words
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            InamorataField(
                label: "E-posta",
                placeholder: "ornek@inamorata.app",
                symbol: "envelope",
                text: $email,
                keyboard: .emailAddress,
                contentType: .emailAddress
            )

            InamorataField(
                label: "Şifre",
                placeholder: mode == .signUp ? "En az 6 karakter" : "Şifreniz",
                symbol: "lock",
                text: $password,
                isSecure: true,
                contentType: mode == .signUp ? .newPassword : .password
            )

            if !errorMessage.isEmpty {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "exclamationmark.circle")
                        .font(.system(size: 13, weight: .semibold))
                    Text(errorMessage)
                        .font(.sans(12))
                        .lineSpacing(2)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(Theme.danger)
                .padding(12)
                .background {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Theme.danger.opacity(0.08))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Theme.danger.opacity(0.25), lineWidth: 1)
                        }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            Button {
                submit()
            } label: {
                HStack(spacing: 8) {
                    Text(mode.actionTitle)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 12, weight: .bold))
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.top, 6)

            HStack(spacing: 12) {
                Rectangle()
                    .fill(Theme.hairline)
                    .frame(height: 1)

                Text("veya")
                    .font(.sans(10, weight: .medium))
                    .tracking(1.4)
                    .foregroundStyle(Theme.textTertiary)

                Rectangle()
                    .fill(Theme.hairline)
                    .frame(height: 1)
            }
            .padding(.vertical, 4)

            Button {
                app.auth.continueAsGuest()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "person.crop.circle.dashed")
                        .font(.system(size: 14, weight: .medium))
                    Text("Misafir olarak devam et")
                }
            }
            .buttonStyle(SecondaryButtonStyle())
            .accessibilityIdentifier("guestButton")
        }
        .animation(.easeInOut(duration: 0.25), value: mode)
    }

    private var footer: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "lock.shield")
                    .font(.system(size: 10, weight: .medium))
                Text("Demo sürüm: hesap bilgileri yalnızca bu cihazda saklanır.")
                    .font(.sans(10))
            }
            .foregroundStyle(Theme.textTertiary)

            Text("INAMORATA · EST. 2024")
                .font(.overline(8))
                .tracking(2.4)
                .foregroundStyle(Theme.textTertiary.opacity(0.7))
        }
        .multilineTextAlignment(.center)
    }

    // MARK: - Aksiyon

    private func submit() {
        do {
            switch mode {
            case .signIn:
                try app.auth.signIn(email: email, password: password)
            case .signUp:
                try app.auth.signUp(name: name, email: email, password: password)
            }
            errorMessage = ""
        } catch {
            withAnimation(.easeInOut(duration: 0.2)) {
                errorMessage = error.localizedDescription
            }
        }
    }
}
