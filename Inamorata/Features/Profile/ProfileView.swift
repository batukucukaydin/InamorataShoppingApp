import SwiftUI

enum ProfileRoute: Hashable {
    case orders
    case wishlist
}

struct ProfileView: View {
    @Environment(AppModel.self) private var app

    @State private var showLogoutConfirm = false
    @State private var showAbout = false
    @State private var showAccount = false

    private var session: UserProfile? {
        app.auth.session
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground(showPattern: true)

                ScrollView {
                    VStack(spacing: 26) {
                        profileHeader
                        statsRow
                        menu
                        logoutButton
                        footer
                    }
                    .padding(Theme.Space.page)
                    .padding(.bottom, 116)
                }
                .scrollIndicators(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ProfileRoute.self) { route in
                switch route {
                case .orders:
                    OrdersView()
                case .wishlist:
                    WishlistView()
                }
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
            .sheet(isPresented: $showAccount) {
                AccountSheet(profile: session)
            }
            .confirmationDialog(
                "Çıkış yapmak istiyor musunuz?",
                isPresented: $showLogoutConfirm,
                titleVisibility: .visible
            ) {
                Button("Çıkış Yap", role: .destructive) {
                    app.auth.logout()
                }
                Button("Vazgeç", role: .cancel) {}
            } message: {
                Text("Sepetiniz ve favorileriniz bu cihazda korunur.")
            }
        }
    }

    // MARK: - Profil başlığı

    private var profileHeader: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Theme.violetGradient)
                    .frame(width: 94, height: 94)

                Circle()
                    .stroke(Theme.champagne.opacity(0.35), lineWidth: 1)
                    .frame(width: 108, height: 108)

                Text(session?.initials ?? "IN")
                    .font(.display(30, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
            }

            VStack(spacing: 5) {
                Text(session?.name ?? "Inamorata")
                    .font(.display(28, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)

                Text(session?.email ?? "")
                    .font(.sans(12))
                    .foregroundStyle(Theme.textSecondary)

                if let session, session.isGuest {
                    Text("MİSAFİR")
                        .font(.overline(7))
                        .tracking(1.8)
                        .foregroundStyle(Theme.champagne)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Capsule().stroke(Theme.champagne.opacity(0.4), lineWidth: 1))
                        .padding(.top, 3)
                }
            }
        }
        .padding(.top, 12)
    }

    // MARK: - İstatistikler

    private var statsRow: some View {
        HStack(spacing: 10) {
            statCard(value: "\(app.orders.orders.count)", label: "Sipariş")
            statCard(value: "\(app.wishlist.count)", label: "Favori")
            statCard(value: "\(app.cart.itemCount)", label: "Sepet")
        }
    }

    private func statCard(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.display(24, weight: .medium))
                .foregroundStyle(Theme.champagne)

            Text(label.uppercasedTR)
                .font(.overline(7))
                .tracking(1.2)
                .foregroundStyle(Theme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.surface)
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Theme.hairline, lineWidth: 1)
                }
        }
    }

    // MARK: - Menü

    private var menu: some View {
        VStack(spacing: 0) {
            NavigationLink(value: ProfileRoute.orders) {
                menuRow(
                    symbol: "shippingbox",
                    title: "Siparişlerim",
                    detail: "\(app.orders.orders.count) sipariş"
                )
            }
            .buttonStyle(.plain)

            Hairline()
                .padding(.leading, 52)

            NavigationLink(value: ProfileRoute.wishlist) {
                menuRow(
                    symbol: "heart",
                    title: "Favorilerim",
                    detail: "\(app.wishlist.count) parça"
                )
            }
            .buttonStyle(.plain)

            Hairline()
                .padding(.leading, 52)

            Button {
                showAccount = true
            } label: {
                menuRow(symbol: "person.crop.circle", title: "Hesap Bilgileri", detail: nil)
            }
            .buttonStyle(.plain)

            Hairline()
                .padding(.leading, 52)

            Button {
                showAbout = true
            } label: {
                menuRow(symbol: "info.circle", title: "Inamorata Hakkında", detail: "v3.0")
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Theme.surface)
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Theme.hairline, lineWidth: 1)
                }
        }
    }

    private func menuRow(symbol: String, title: String, detail: String?) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Theme.violet.opacity(0.16))
                    .frame(width: 36, height: 36)

                Image(systemName: symbol)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Theme.violetBright)
            }

            Text(title)
                .font(.sans(14, weight: .medium))
                .foregroundStyle(Theme.textPrimary)

            Spacer()

            if let detail {
                Text(detail)
                    .font(.sans(10))
                    .foregroundStyle(Theme.textTertiary)
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Theme.textTertiary)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }

    // MARK: - Çıkış

    private var logoutButton: some View {
        Button {
            showLogoutConfirm = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 13, weight: .medium))
                Text("Çıkış Yap")
                    .font(.sans(14, weight: .medium))
            }
            .foregroundStyle(Theme.danger)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.danger.opacity(0.06))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Theme.danger.opacity(0.22), lineWidth: 1)
                    }
            }
        }
        .buttonStyle(.plain)
    }

    private var footer: some View {
        VStack(spacing: 8) {
            HStack(spacing: 7) {
                BrandMark(size: 17)
                Wordmark(height: 13)
            }
            .opacity(0.4)

            Text("INAMORATA v3.0 · İSTANBUL")
                .font(.overline(7))
                .tracking(1.8)
                .foregroundStyle(Theme.textTertiary)
        }
        .padding(.top, 8)
    }
}

// MARK: - Hesap sayfası

struct AccountSheet: View {
    let profile: UserProfile?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            ScreenBackground()

            ScrollView {
                VStack(spacing: 22) {
                    HStack {
                        Spacer()
                        GlassIconButton(symbol: "xmark") { dismiss() }
                    }

                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Theme.violetGradient)
                                .frame(width: 76, height: 76)

                            Text(profile?.initials ?? "IN")
                                .font(.display(24, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                        }

                        Text(profile?.name ?? "Inamorata")
                            .font(.display(25, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                    }

                    SurfaceCard {
                        VStack(spacing: 14) {
                            accountRow(title: "E-posta", value: profile?.email ?? "-")
                            Hairline()
                            accountRow(title: "Üyelik", value: profile.map { Formatters.date($0.joined) } ?? "-")
                            Hairline()
                            accountRow(
                                title: "Hesap Türü",
                                value: profile?.isGuest == true ? "Misafir" : "Demo Hesap"
                            )
                        }
                    }

                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "lock.shield")
                            .font(.system(size: 11, weight: .medium))
                        Text("Bu sürümde hesap bilgileri yalnızca cihazınızda tutulur. Firebase Auth entegrasyonu bir sonraki adım olarak planlandı.")
                            .font(.sans(10))
                            .lineSpacing(3)
                    }
                    .foregroundStyle(Theme.textTertiary)
                }
                .padding(Theme.Space.page)
                .padding(.bottom, 20)
            }
            .scrollIndicators(.hidden)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
    }

    private func accountRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.sans(12))
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.sans(12, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.trailing)
        }
    }
}
