import SwiftUI

struct OrderDetailView: View {
    let order: Order

    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss

    private var status: OrderStatus {
        order.status()
    }

    var body: some View {
        ZStack {
            ScreenBackground(showPattern: true)

            VStack(spacing: 0) {
                topBar

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        statusCard
                        itemsCard
                        addressCard
                        paymentCard
                        reorderButton
                        demoNote
                    }
                    .padding(.horizontal, Theme.Space.page)
                    .padding(.bottom, 30)
                }
                .scrollIndicators(.hidden)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Üst bar

    private var topBar: some View {
        HStack {
            GlassIconButton(symbol: "chevron.left") {
                dismiss()
            }
            .accessibilityLabel("Geri")

            Spacer()

            VStack(spacing: 3) {
                OverlineLabel(text: "Sipariş Detayı")
                Text(order.id)
                    .font(.display(19, weight: .medium))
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

    // MARK: - Durum

    private var statusCard: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        OverlineLabel(text: "Sipariş Durumu")
                        Text(status.title)
                            .font(.display(25, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                        Text(statusDetail)
                            .font(.sans(11))
                            .foregroundStyle(Theme.textSecondary)
                            .lineSpacing(3)
                    }

                    Spacer()

                    Image(systemName: status.symbol)
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(Theme.champagne)
                        .frame(width: 48, height: 48)
                        .background(Circle().fill(Theme.violet.opacity(0.16)))
                }

                Hairline()

                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(OrderStatus.allCases.enumerated()), id: \.offset) { index, step in
                        timelineRow(step: step, isLast: index == OrderStatus.allCases.count - 1)
                    }
                }
            }
        }
    }

    private func timelineRow(step: OrderStatus, isLast: Bool) -> some View {
        let isReached = step.step <= status.step
        let isCurrent = step == status

        return HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .stroke(isReached ? Theme.champagne : Theme.hairline, lineWidth: 1)
                        .frame(width: 18, height: 18)

                    if isReached {
                        Circle()
                            .fill(Theme.champagne)
                            .frame(width: isCurrent ? 8 : 5, height: isCurrent ? 8 : 5)
                    }
                }

                if !isLast {
                    Rectangle()
                        .fill(step.step < status.step ? Theme.champagne.opacity(0.4) : Theme.hairline)
                        .frame(width: 1, height: 30)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(step.title)
                    .font(.sans(12, weight: isReached ? .semibold : .regular))
                    .foregroundStyle(isReached ? Theme.textPrimary : Theme.textTertiary)

                Text(step == .preparing ? "Atölyede hazırlanıyor" : (step == .shipped ? "Yola çıktı" : "Kapınıza ulaştı"))
                    .font(.sans(9))
                    .foregroundStyle(Theme.textTertiary)
            }
            .padding(.top, 1)

            Spacer()

            Text(estimatedDate(for: step))
                .font(.sans(9))
                .foregroundStyle(isReached ? Theme.textSecondary : Theme.textTertiary)
                .padding(.top, 2)
        }
        .padding(.bottom, isLast ? 0 : 2)
    }

    private var statusDetail: String {
        switch status {
        case .preparing:
            return "Siparişiniz atölyede özenle hazırlanıyor. Kargoya verildiğinde sizi bilgilendireceğiz."
        case .shipped:
            return "Siparişiniz yola çıktı. Takip numarası e-posta adresinize gönderildi."
        case .delivered:
            return "Siparişiniz teslim edildi. İyi günlerde kullanmanızı dileriz."
        }
    }

    private func estimatedDate(for step: OrderStatus) -> String {
        let offset: Int

        switch step {
        case .preparing: offset = 0
        case .shipped: offset = 2
        case .delivered: offset = 4
        }

        guard let date = Calendar.current.date(byAdding: .day, value: offset, to: order.date) else {
            return ""
        }

        return Formatters.date(date)
    }

    // MARK: - Ürünler

    private var itemsCard: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 14) {
                OverlineLabel(text: "Ürünler")

                ForEach(Array(order.lines.enumerated()), id: \.offset) { index, line in
                    HStack(spacing: 12) {
                        RemoteImage(url: line.product.imageURL)
                            .frame(width: 52, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(line.product.name)
                                .font(.display(15, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                                .lineLimit(1)

                            HStack(spacing: 6) {
                                if let size = line.size {
                                    Text(size)
                                        .font(.sans(9, weight: .medium))
                                        .foregroundStyle(Theme.textSecondary)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Capsule().fill(Theme.surfaceRaised))
                                }

                                Text("\(line.quantity) adet")
                                    .font(.sans(10))
                                    .foregroundStyle(Theme.textTertiary)
                            }
                        }

                        Spacer()

                        PriceLabel(price: line.totalPrice, size: 13)
                    }

                    if index < order.lines.count - 1 {
                        Hairline().padding(.leading, 64)
                    }
                }
            }
        }
    }

    // MARK: - Adres

    private var addressCard: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 10) {
                OverlineLabel(text: "Teslimat Adresi")

                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 14, weight: .light))
                        .foregroundStyle(Theme.champagne)
                        .frame(width: 20)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(order.address.fullName)
                            .font(.sans(13, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        Text(order.address.oneLine)
                            .font(.sans(11))
                            .foregroundStyle(Theme.textSecondary)
                            .lineSpacing(3)
                        Text(order.address.phone)
                            .font(.sans(10))
                            .foregroundStyle(Theme.textTertiary)
                    }

                    Spacer()
                }
            }
        }
    }

    // MARK: - Ödeme

    private var paymentCard: some View {
        SurfaceCard {
            VStack(spacing: 12) {
                HStack {
                    OverlineLabel(text: "Ödeme")
                    Spacer()
                    Text("••\(order.cardLast4)")
                        .font(.sans(12, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                }

                summaryRow(title: "Ara toplam", value: Formatters.price(order.subtotal))

                if order.discount > 0 {
                    summaryRow(
                        title: order.promoCode.map { "İndirim (\($0))" } ?? "İndirim",
                        value: "−\(Formatters.price(order.discount))",
                        tint: Theme.success
                    )
                }

                summaryRow(
                    title: "Kargo",
                    value: order.shipping == 0 ? "Ücretsiz" : Formatters.price(order.shipping)
                )

                Hairline()

                HStack {
                    Text("Toplam")
                        .font(.sans(14, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    PriceLabel(price: order.total, size: 18)
                }
            }
        }
    }

    private func summaryRow(title: String, value: String, tint: Color = Theme.textPrimary) -> some View {
        HStack {
            Text(title)
                .font(.sans(12))
                .foregroundStyle(tint == Theme.textPrimary ? Theme.textSecondary : tint)
            Spacer()
            Text(value)
                .font(.sans(12, weight: .medium))
                .foregroundStyle(tint)
        }
    }

    // MARK: - Alt

    private var reorderButton: some View {
        Button {
            app.reorder(order)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 14, weight: .semibold))
                Text("Yeniden Sipariş Ver")
            }
        }
        .buttonStyle(PrimaryButtonStyle())
        .accessibilityIdentifier("reorderButton")
    }

    private var demoNote: some View {
        HStack(spacing: 8) {
            Image(systemName: "info.circle")
                .font(.system(size: 11, weight: .medium))
            Text("Durum bilgisi demo amaçlıdır; sipariş tarihine göre otomatik güncellenir.")
                .font(.sans(9))
        }
        .foregroundStyle(Theme.textTertiary)
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
    }
}
