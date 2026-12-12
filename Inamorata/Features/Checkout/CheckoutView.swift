import SwiftUI
import Observation
import Combine
import UIKit

enum CheckoutField: Hashable {
    case name
    case phone
    case city
    case district
    case address
    case card
    case expiry
    case cvv
    case holder
}

@MainActor
@Observable
final class CheckoutViewModel {
    var fullName = ""
    var phone = ""
    var city = ""
    var district = ""
    var addressLine = ""
    var note = ""
    var cardNumber = ""
    var expiry = ""
    var cvv = ""
    var cardHolder = ""

    var errors: [CheckoutField: String] = [:]
    var isProcessing = false

    func validate() -> Bool {
        var newErrors: [CheckoutField: String] = [:]

        if fullName.trimmingCharacters(in: .whitespacesAndNewlines).count < 3 {
            newErrors[.name] = "Ad ve soyadınızı girin."
        }
        if phone.filter(\.isNumber).count < 10 {
            newErrors[.phone] = "Geçerli bir telefon numarası girin."
        }
        if city.trimmingCharacters(in: .whitespaces).isEmpty {
            newErrors[.city] = "Şehir girin."
        }
        if district.trimmingCharacters(in: .whitespaces).isEmpty {
            newErrors[.district] = "İlçe girin."
        }
        if addressLine.trimmingCharacters(in: .whitespacesAndNewlines).count < 10 {
            newErrors[.address] = "Açık adresinizi girin."
        }
        if cardNumber.filter(\.isNumber).count != 16 {
            newErrors[.card] = "16 haneli kart numarası girin."
        }

        let expiryDigits = expiry.filter(\.isNumber)
        let month = Int(expiryDigits.prefix(2)) ?? 0
        if expiryDigits.count != 4 || month < 1 || month > 12 {
            newErrors[.expiry] = "AA/YY formatında girin."
        }
        if cvv.filter(\.isNumber).count != 3 {
            newErrors[.cvv] = "3 haneli CVV girin."
        }
        if cardHolder.trimmingCharacters(in: .whitespaces).isEmpty {
            newErrors[.holder] = "Kart sahibinin adını girin."
        }

        errors = newErrors
        return newErrors.isEmpty
    }

    func shippingAddress() -> ShippingAddress {
        ShippingAddress(
            fullName: fullName.trimmingCharacters(in: .whitespacesAndNewlines),
            phone: phone.trimmingCharacters(in: .whitespacesAndNewlines),
            city: city.trimmingCharacters(in: .whitespacesAndNewlines),
            district: district.trimmingCharacters(in: .whitespacesAndNewlines),
            addressLine: addressLine.trimmingCharacters(in: .whitespacesAndNewlines),
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}

struct CheckoutView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss

    @State private var model = CheckoutViewModel()
    @State private var completedOrder: Order?

    private let hidesStatusBar = ProcessInfo.processInfo.arguments.contains("-hide-status-bar")

    var body: some View {
        ZStack {
            ScreenBackground()

            if let completedOrder {
                OrderSuccessView(order: completedOrder) {
                    dismiss()
                    app.selectedTab = .home
                }
                .transition(.opacity)
            } else {
                CheckoutForm(
                    model: model,
                    lines: app.cart.lines,
                    itemCount: app.cart.itemCount,
                    discount: app.cart.discount,
                    total: app.cart.total,
                    onClose: { dismiss() },
                    onSubmit: submit
                )
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: completedOrder?.id)
        .sensoryFeedback(.success, trigger: completedOrder?.id) { _, newValue in
            newValue != nil
        }
        .statusBarHidden(hidesStatusBar)
    }

    private func submit() {
        guard model.validate() else { return }

        let address = model.shippingAddress()
        let last4 = Formatters.lastFour(model.cardNumber)
        model.isProcessing = true

        Task {
            try? await Task.sleep(for: .seconds(1.2))

            let order = app.completeCheckout(address: address, cardLast4: last4)
            model.isProcessing = false

            withAnimation(.easeInOut(duration: 0.35)) {
                completedOrder = order
            }
        }
    }
}

// MARK: - Form

private struct CheckoutForm: View {
    @Bindable var model: CheckoutViewModel
    let lines: [CartLine]
    let itemCount: Int
    let discount: Int
    let total: Int
    let onClose: () -> Void
    let onSubmit: () -> Void

    @State private var keyboardVisible = false

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    orderSummary

                    formSection("Teslimat Bilgileri") {
                        VStack(spacing: 14) {
                            InamorataField(
                                label: "Ad Soyad",
                                placeholder: "Adınız ve soyadınız",
                                symbol: "person",
                                text: $model.fullName,
                                contentType: .name,
                                autocapitalization: .words,
                                error: model.errors[.name]
                            )

                            InamorataField(
                                label: "Telefon",
                                placeholder: "05xx xxx xx xx",
                                symbol: "phone",
                                text: $model.phone,
                                keyboard: .phonePad,
                                contentType: .telephoneNumber,
                                error: model.errors[.phone]
                            )

                            HStack(alignment: .top, spacing: 12) {
                                InamorataField(
                                    label: "Şehir",
                                    placeholder: "İstanbul",
                                    text: $model.city,
                                    autocapitalization: .words,
                                    error: model.errors[.city]
                                )

                                InamorataField(
                                    label: "İlçe",
                                    placeholder: "Kadıköy",
                                    text: $model.district,
                                    autocapitalization: .words,
                                    error: model.errors[.district]
                                )
                            }

                            InamorataField(
                                label: "Açık Adres",
                                placeholder: "Mahalle, sokak, bina ve daire no",
                                symbol: "mappin.and.ellipse",
                                text: $model.addressLine,
                                autocapitalization: .sentences,
                                error: model.errors[.address]
                            )

                            InamorataField(
                                label: "Adres Notu (Opsiyonel)",
                                placeholder: "Kurye için bir not bırakın",
                                symbol: "text.bubble",
                                text: $model.note,
                                autocapitalization: .sentences
                            )
                        }
                    }

                    formSection("Kart Bilgileri") {
                        VStack(spacing: 14) {
                            InamorataField(
                                label: "Kart Numarası",
                                placeholder: "0000 0000 0000 0000",
                                symbol: "creditcard",
                                text: Binding(
                                    get: { model.cardNumber },
                                    set: { model.cardNumber = Formatters.cardNumber($0) }
                                ),
                                keyboard: .numberPad,
                                contentType: .creditCardNumber,
                                error: model.errors[.card]
                            )

                            HStack(alignment: .top, spacing: 12) {
                                InamorataField(
                                    label: "Son Kullanma",
                                    placeholder: "AA/YY",
                                    text: Binding(
                                        get: { model.expiry },
                                        set: { model.expiry = Formatters.expiry($0) }
                                    ),
                                    keyboard: .numberPad,
                                    error: model.errors[.expiry]
                                )

                                InamorataField(
                                    label: "CVV",
                                    placeholder: "123",
                                    text: Binding(
                                        get: { model.cvv },
                                        set: { model.cvv = String($0.filter(\.isNumber).prefix(3)) }
                                    ),
                                    keyboard: .numberPad,
                                    error: model.errors[.cvv]
                                )
                            }

                            InamorataField(
                                label: "Kart Üzerindeki İsim",
                                placeholder: "Kart sahibinin adı",
                                symbol: "person.text.rectangle",
                                text: $model.cardHolder,
                                autocapitalization: .words,
                                error: model.errors[.holder]
                            )
                        }
                    }

                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "lock.shield")
                            .font(.system(size: 11, weight: .medium))
                        Text("Demo ödeme: gerçek tahsilat yapılmaz. Yalnızca kart numaranızın son 4 hanesi sipariş kaydına yazılır.")
                            .font(.sans(10))
                            .lineSpacing(3)
                    }
                    .foregroundStyle(Theme.textTertiary)
                }
                .padding(Theme.Space.page)
                .padding(.bottom, 18)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if keyboardVisible {
                keyboardBar
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                payBar
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            withAnimation(.easeOut(duration: 0.2)) {
                keyboardVisible = true
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            withAnimation(.easeOut(duration: 0.2)) {
                keyboardVisible = false
            }
        }
    }

    // MARK: - Parçalar

    private var header: some View {
        HStack {
            GlassIconButton(symbol: "xmark", action: onClose)
                .accessibilityLabel("Kapat")

            Spacer()

            VStack(spacing: 3) {
                Text("Ödeme")
                    .font(.sans(15, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                Text("GÜVENLİ DEMO")
                    .font(.overline(7))
                    .tracking(1.8)
                    .foregroundStyle(Theme.textTertiary)
            }

            Spacer()

            Color.clear
                .frame(width: 42, height: 42)
        }
        .padding(.horizontal, Theme.Space.page)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    private var orderSummary: some View {
        SurfaceCard {
            VStack(spacing: 12) {
                HStack {
                    OverlineLabel(text: "Sipariş Özeti")
                    Spacer()
                    Text("\(itemCount) PARÇA")
                        .font(.overline(8))
                        .tracking(1.4)
                        .foregroundStyle(Theme.textTertiary)
                }

                ForEach(Array(lines.prefix(3))) { line in
                    HStack(spacing: 10) {
                        Text("\(line.quantity)×")
                            .font(.sans(11, weight: .semibold))
                            .foregroundStyle(Theme.champagne)

                        Text(line.product.name)
                            .font(.sans(12))
                            .foregroundStyle(Theme.textSecondary)
                            .lineLimit(1)

                        Spacer()

                        Text(Formatters.price(line.totalPrice))
                            .font(.sans(11))
                            .foregroundStyle(Theme.textPrimary)
                    }
                }

                if lines.count > 3 {
                    Text("+ \(lines.count - 3) ürün daha")
                        .font(.sans(10))
                        .foregroundStyle(Theme.textTertiary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if discount > 0 {
                    HStack {
                        Text("İndirim")
                            .font(.sans(12))
                            .foregroundStyle(Theme.success)
                        Spacer()
                        Text("−\(Formatters.price(discount))")
                            .font(.sans(12, weight: .medium))
                            .foregroundStyle(Theme.success)
                    }
                }

                Hairline()

                HStack {
                    Text("Toplam")
                        .font(.sans(13, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)

                    Spacer()

                    PriceLabel(price: total, size: 16)
                }
            }
        }
    }

    private func formSection<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Rectangle()
                    .fill(Theme.champagne)
                    .frame(width: 3, height: 12)

                Text(title.uppercasedTR)
                    .font(.overline(9))
                    .tracking(1.8)
                    .foregroundStyle(Theme.textSecondary)
            }

            content()
        }
    }

    private var keyboardBar: some View {
        HStack(spacing: 12) {
            Text("Formu tamamlayınca klavyeyi kapatın")
                .font(.sans(10))
                .foregroundStyle(Theme.textTertiary)

            Spacer()

            Button {
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil,
                    from: nil,
                    for: nil
                )
            } label: {
                Text("Bitti")
                    .font(.sans(12, weight: .semibold))
                    .foregroundStyle(Theme.champagne)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Theme.surfaceRaised))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("dismissKeyboardButton")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background {
            Theme.surface.ignoresSafeArea()
        }
    }

    private var payBar: some View {
        VStack(spacing: 10) {
            HStack {
                Text("ÖDENECEK")
                    .font(.overline(8))
                    .tracking(1.6)
                    .foregroundStyle(Theme.textSecondary)

                Spacer()

                PriceLabel(price: total, size: 20)
            }

            Button(action: onSubmit) {
                HStack(spacing: 8) {
                    if model.isProcessing {
                        ProgressView()
                            .tint(Theme.textPrimary)
                            .scaleEffect(0.85)
                        Text("Ödeme alınıyor…")
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 12, weight: .semibold))
                        Text("Siparişi Tamamla")
                    }
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(model.isProcessing)
            .accessibilityIdentifier("submitOrderButton")
        }
        .padding(.horizontal, Theme.Space.page)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background {
            Theme.background.ignoresSafeArea()
        }
    }
}

// MARK: - Başarı ekranı

struct OrderSuccessView: View {
    let order: Order
    let onContinue: () -> Void

    @State private var appeared = false

    private var firstName: String {
        order.address.fullName
            .split(separator: " ")
            .first
            .map(String.init) ?? ""
    }

    var body: some View {
        ZStack {
            ScreenBackground(showPattern: true)

            ScrollView {
                VStack(spacing: 26) {
                    Spacer(minLength: 46)

                    ZStack {
                        Circle()
                            .fill(Theme.violet.opacity(0.16))
                            .frame(width: 138, height: 138)
                            .scaleEffect(appeared ? 1 : 0.6)

                        Circle()
                            .stroke(Theme.champagne.opacity(0.4), lineWidth: 1)
                            .frame(width: 108, height: 108)

                        Image(systemName: "checkmark")
                            .font(.system(size: 40, weight: .light))
                            .foregroundStyle(Theme.champagne)
                    }
                    .opacity(appeared ? 1 : 0)

                    VStack(spacing: 10) {
                        OverlineLabel(text: "Sipariş Onaylandı")

                        Text("Teşekkürler,\n\(firstName).")
                            .font(.display(33, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                            .multilineTextAlignment(.center)

                        Text("Sipariş numaran \(order.id)")
                            .font(.sans(12))
                            .foregroundStyle(Theme.textSecondary)
                    }

                    SurfaceCard {
                        VStack(spacing: 12) {
                            successRow(title: "Ürünler", value: "\(order.itemCount) parça")
                            successRow(title: "Ara toplam", value: Formatters.price(order.subtotal))

                            if order.discount > 0 {
                                successRow(
                                    title: order.promoCode.map { "İndirim (\($0))" } ?? "İndirim",
                                    value: "−\(Formatters.price(order.discount))"
                                )
                            }

                            successRow(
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

                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 16, weight: .light))
                            .foregroundStyle(Theme.champagne)
                            .frame(width: 24)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(order.address.fullName)
                                .font(.sans(12, weight: .semibold))
                                .foregroundStyle(Theme.textPrimary)
                            Text(order.address.oneLine)
                                .font(.sans(11))
                                .foregroundStyle(Theme.textSecondary)
                                .lineSpacing(3)
                        }

                        Spacer()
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

                    Spacer(minLength: 6)

                    Button("Alışverişe Devam Et", action: onContinue)
                        .buttonStyle(PrimaryButtonStyle())

                    Text("Siparişinizi profilinizdeki “Siparişlerim” bölümünden takip edebilirsiniz.")
                        .font(.sans(10))
                        .foregroundStyle(Theme.textTertiary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }
                .padding(.horizontal, Theme.Space.page)
                .padding(.bottom, 26)
            }
            .scrollIndicators(.hidden)
        }
        .onAppear {
            withAnimation(.spring(response: 0.65, dampingFraction: 0.72)) {
                appeared = true
            }
        }
    }

    private func successRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.sans(12))
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.sans(12, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
        }
    }
}
