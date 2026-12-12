import SwiftUI

struct CartView: View {
    @Environment(AppModel.self) private var app
    @State private var showCheckout = false

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()

                if app.cart.lines.isEmpty {
                    EmptyStateView(
                        symbol: "bag",
                        title: "Sepetiniz boş",
                        message: "Atölyeden seçtiğiniz parçalar burada sizi bekleyecek.",
                        actionTitle: "Keşfetmeye Başla",
                        action: { app.selectedTab = .home }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 22) {
                            header

                            VStack(spacing: 12) {
                                ForEach(app.cart.lines) { line in
                                    CartLineRow(line: line)
                                }
                            }

                            shippingProgress
                            summary
                            assuranceNote
                        }
                        .padding(Theme.Space.page)
                        .padding(.bottom, 24)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .withProductDestination()
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !app.cart.lines.isEmpty {
                    checkoutBar
                }
            }
            .fullScreenCover(isPresented: $showCheckout) {
                CheckoutView()
            }
        }
    }

    // MARK: - Parçalar

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 7) {
                OverlineLabel(text: "Alışveriş Torbası")
                Text("Sepet")
                    .font(.display(32, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
            }

            Spacer()

            Text("\(app.cart.itemCount) parça")
                .font(.sans(11, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
        }
    }

    private var shippingProgress: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "shippingbox")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.champagne)

                Text(
                    app.cart.shipping == 0
                    ? "Kargonuz ücretsiz."
                    : "Ücretsiz kargo için \(Formatters.price(app.cart.freeShippingRemaining)) kaldı."
                )
                .font(.sans(12, weight: .medium))
                .foregroundStyle(Theme.textSecondary)

                Spacer()
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Theme.surfaceRaised)

                    Capsule()
                        .fill(Theme.champagneGradient)
                        .frame(width: max(8, proxy.size.width * app.cart.freeShippingProgress))
                }
            }
            .frame(height: 5)
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.surface)
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Theme.hairline, lineWidth: 1)
                }
        }
    }

    private var summary: some View {
        SurfaceCard {
            VStack(spacing: 12) {
                summaryRow(title: "Ara toplam", value: Formatters.price(app.cart.subtotal))
                summaryRow(
                    title: "Kargo",
                    value: app.cart.shipping == 0 ? "Ücretsiz" : Formatters.price(app.cart.shipping)
                )

                Hairline()
                    .padding(.vertical, 3)

                HStack {
                    Text("Toplam")
                        .font(.sans(16, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)

                    Spacer()

                    PriceLabel(price: app.cart.total, size: 20)
                }
            }
        }
    }

    private func summaryRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.sans(13))
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.sans(13, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
        }
    }

    private var assuranceNote: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.shield")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
            Text("Demo ödeme · Kart bilgileri cihazda saklanmaz")
                .font(.sans(10))
                .foregroundStyle(Theme.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }

    private var checkoutBar: some View {
        VStack(spacing: 0) {
            Hairline()

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("TOPLAM")
                        .font(.overline(8))
                        .tracking(1.6)
                        .foregroundStyle(Theme.textSecondary)

                    PriceLabel(price: app.cart.total, size: 18)
                }

                Button("Ödemeye Geç") {
                    showCheckout = true
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("goToCheckoutButton")
            }
            .padding(.horizontal, Theme.Space.page)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
        .background {
            Theme.background.ignoresSafeArea()
        }
    }
}

// MARK: - Satır

private struct CartLineRow: View {
    let line: CartLine
    @Environment(AppModel.self) private var app

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            NavigationLink(value: line.product) {
                RemoteImage(url: line.product.imageURL)
                    .frame(width: 84, height: 106)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(line.product.name)
                            .font(.display(16, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                            .lineLimit(1)

                        HStack(spacing: 6) {
                            if let size = line.size {
                                Text(size)
                                    .font(.sans(9, weight: .medium))
                                    .foregroundStyle(Theme.textSecondary)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(Capsule().fill(Theme.surfaceRaised))
                            }

                            Text(line.product.category.title.uppercasedTR)
                                .font(.overline(7))
                                .tracking(1.1)
                                .foregroundStyle(Theme.textTertiary)
                        }
                    }

                    Spacer(minLength: 0)

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            app.cart.remove(line)
                        }
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Theme.textTertiary)
                            .frame(width: 26, height: 26)
                            .background(Circle().fill(Theme.surfaceRaised))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Sepetten çıkar")
                }

                HStack {
                    QuantityStepper(
                        quantity: line.quantity,
                        compact: true,
                        onDecrement: { app.cart.decrement(line) },
                        onIncrement: { app.cart.increment(line) }
                    )

                    Spacer()

                    PriceLabel(price: line.totalPrice, size: 14)
                }
            }
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Theme.surface)
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Theme.hairline, lineWidth: 1)
                }
        }
    }
}
