import SwiftUI

struct OrdersView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            ScreenBackground()

            VStack(spacing: 0) {
                topBar

                if app.orders.orders.isEmpty {
                    EmptyStateView(
                        symbol: "shippingbox",
                        title: "Henüz siparişiniz yok",
                        message: "İlk siparişiniz burada; kargosu, detayı ve hikâyesiyle birlikte görünecek.",
                        actionTitle: "Keşfetmeye Başla",
                        action: {
                            dismiss()
                            app.selectedTab = .home
                        }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 14) {
                            ForEach(app.orders.orders) { order in
                                NavigationLink(value: order) {
                                    OrderCard(order: order)
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("orderCard")
                            }
                        }
                        .padding(.horizontal, Theme.Space.page)
                        .padding(.bottom, 30)
                    }
                    .scrollIndicators(.hidden)
                }
            }
        }
        .navigationDestination(for: Order.self) { order in
            OrderDetailView(order: order)
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
    }

    private var topBar: some View {
        HStack {
            GlassIconButton(symbol: "chevron.left") { dismiss() }
                .accessibilityLabel("Geri")

            Spacer()

            VStack(spacing: 3) {
                OverlineLabel(text: "Geçmiş")
                Text("Siparişler")
                    .font(.display(20, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
            }

            Spacer()

            Color.clear
                .frame(width: 42, height: 42)
        }
        .padding(.horizontal, Theme.Space.page)
        .padding(.top, 4)
        .padding(.bottom, 16)
    }
}

private struct OrderCard: View {
    let order: Order

    private var status: OrderStatus {
        order.status()
    }

    private var statusTint: Color {
        switch status {
        case .preparing: return Theme.violetBright
        case .shipped: return Theme.champagne
        case .delivered: return Theme.success
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(order.id)
                    .font(.sans(12, weight: .semibold))
                    .foregroundStyle(Theme.champagne)

                Spacer()

                Text(status.title.uppercasedTR)
                    .font(.overline(7))
                    .tracking(1.2)
                    .foregroundStyle(statusTint)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(statusTint.opacity(0.16)))
            }

            HStack(spacing: 6) {
                Text(Formatters.date(order.date))
                Text("·")
                Text("\(order.itemCount) parça")
                Text("·")
                Text("••\(order.cardLast4)")
            }
            .font(.sans(10))
            .foregroundStyle(Theme.textTertiary)

            HStack(spacing: -12) {
                ForEach(Array(order.lines.prefix(3))) { line in
                    RemoteImage(url: line.product.imageURL)
                        .frame(width: 46, height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .stroke(Theme.surface, lineWidth: 2)
                        }
                }

                if order.lines.count > 3 {
                    Text("+\(order.lines.count - 3)")
                        .font(.sans(9, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 40, height: 56)
                        .background(RoundedRectangle(cornerRadius: 9).fill(Theme.surfaceRaised))
                }

                Spacer()
            }

            Hairline()

            HStack(alignment: .firstTextBaseline) {
                Text(order.lines.first?.product.name ?? "Sipariş")
                    .font(.display(15, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)

                Spacer()

                PriceLabel(price: order.total, size: 14)
            }
        }
        .padding(16)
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
