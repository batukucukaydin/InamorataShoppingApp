import SwiftUI

struct ProductDetailView: View {
    let product: Product

    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss

    @State private var selectedSize: String?
    @State private var quantity = 1
    @State private var showAR = false
    @State private var showSizeGuide = false
    @State private var showReviewSheet = false
    @State private var currentPage = 0

    private var isFavorite: Bool {
        app.wishlist.contains(product.id)
    }

    private var reviewSummary: ReviewSummary {
        app.reviews.summary(for: product.id)
    }

    private var productReviews: [ProductReview] {
        app.reviews.reviews(for: product.id)
    }

    private var shareText: String {
        "\(product.name) — \(product.subtitle)\nInamorata Atelier"
    }

    var body: some View {
        ZStack {
            ScreenBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    gallery

                    VStack(alignment: .leading, spacing: 24) {
                        titleBlock
                        priceRow
                        Hairline()

                        if product.hasSizeChoice {
                            sizeSection
                        }

                        quantityRow
                        descriptionSection
                        arSection
                        highlightsSection
                        reviewsSection
                        RelatedProductsRail(product: product)
                        deliveryCard
                    }
                    .padding(.horizontal, Theme.Space.page)
                    .padding(.top, 22)
                    .padding(.bottom, 34)
                }
            }
            .scrollIndicators(.hidden)
            .ignoresSafeArea(edges: .top)
        }
        .overlay(alignment: .top) {
            ZStack(alignment: .top) {
                LinearGradient(
                    stops: [
                        .init(color: Theme.background.opacity(0.96), location: 0),
                        .init(color: Theme.background.opacity(0.78), location: 0.45),
                        .init(color: .clear, location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 220)
                .allowsHitTesting(false)

                topBar
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            bottomBar
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
        .fullScreenCover(isPresented: $showAR) {
            ARStageView(product: product)
        }
        .sheet(isPresented: $showSizeGuide) {
            SizeGuideSheet(product: product)
        }
        .sheet(isPresented: $showReviewSheet) {
            ReviewSheet(product: product)
        }
        .onAppear {
            if selectedSize == nil {
                selectedSize = product.sizes.first
            }

            app.markViewed(product)
        }
        .sensoryFeedback(.success, trigger: app.cart.itemCount) { oldValue, newValue in
            newValue > oldValue
        }
    }

    // MARK: - Galeri

    private var gallery: some View {
        ZStack(alignment: .bottom) {
            if product.galleryURLs.count > 1 {
                TabView(selection: $currentPage) {
                    ForEach(Array(product.galleryURLs.enumerated()), id: \.offset) { index, url in
                        RemoteImage(url: url)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 540)
            } else {
                RemoteImage(url: product.galleryURLs.first)
                    .frame(height: 540)
                    .frame(maxWidth: .infinity)
            }

            LinearGradient(
                colors: [.clear, Theme.background.opacity(0.55), Theme.background],
                startPoint: .center,
                endPoint: .bottom
            )
            .frame(height: 240)
            .allowsHitTesting(false)

            if product.galleryURLs.count > 1 {
                HStack(spacing: 6) {
                    ForEach(0..<product.galleryURLs.count, id: \.self) { index in
                        Capsule()
                            .fill(index == currentPage ? Theme.champagne : Color.white.opacity(0.25))
                            .frame(width: index == currentPage ? 18 : 6, height: 6)
                    }
                }
                .padding(.bottom, 30)
                .animation(.easeInOut(duration: 0.2), value: currentPage)
            }
        }
        .frame(height: 540)
    }

    private var topBar: some View {
        HStack {
            GlassIconButton(symbol: "chevron.left") {
                dismiss()
            }
            .accessibilityLabel("Geri")
            .accessibilityIdentifier("backButton")

            Spacer()

            HStack(spacing: 10) {
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .frame(width: 42, height: 42)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay {
                            Circle().stroke(Color.white.opacity(0.12), lineWidth: 1)
                        }
                }
                .accessibilityLabel("Ürünü paylaş")

                FavoriteButton(isFavorite: isFavorite, size: 42) {
                    app.toggleWishlist(product)
                }
            }
        }
        .padding(.horizontal, Theme.Space.page)
        .padding(.top, 4)
    }

    // MARK: - Bilgi

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                OverlineLabel(text: product.category.title)

                if product.isNew {
                    Text("YENİ")
                        .font(.overline(7))
                        .tracking(1.4)
                        .foregroundStyle(Theme.backgroundDeep)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Theme.champagne))
                }
            }

            Text(product.name)
                .font(.display(33, weight: .medium))
                .foregroundStyle(Theme.textPrimary)

            Text(product.subtitle)
                .font(.sans(13))
                .foregroundStyle(Theme.textSecondary)

            if reviewSummary.count > 0 {
                HStack(spacing: 7) {
                    RatingStars(rating: reviewSummary.average, size: 10)

                    Text(String(format: "%.1f", reviewSummary.average))
                        .font(.sans(12, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)

                    Text("(\(reviewSummary.count) değerlendirme)")
                        .font(.sans(10))
                        .foregroundStyle(Theme.textTertiary)
                }
                .padding(.top, 2)
            }
        }
    }

    private var priceRow: some View {
        HStack(spacing: 12) {
            PriceLabel(
                price: product.price,
                oldPrice: product.originalPrice,
                size: 22
            )

            if let discount = product.discountPercent {
                Text("−%\(discount)")
                    .font(.sans(10, weight: .bold))
                    .foregroundStyle(Theme.backgroundDeep)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Theme.champagne))
            }

            Spacer()
        }
    }

    private var sizeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Beden")
                    .font(.sans(13, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                Spacer()

                Button {
                    showSizeGuide = true
                } label: {
                    HStack(spacing: 4) {
                        Text("Beden rehberi")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 8, weight: .semibold))
                    }
                    .font(.sans(11))
                    .foregroundStyle(Theme.textTertiary)
                    .underline()
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                ForEach(product.sizes, id: \.self) { size in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedSize = size
                        }
                    } label: {
                        Text(size)
                            .font(.sans(13, weight: .medium))
                            .foregroundStyle(selectedSize == size ? Theme.backgroundDeep : Theme.textSecondary)
                            .frame(minWidth: 48)
                            .frame(height: 40)
                            .background {
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .fill(selectedSize == size ? Theme.champagne : Theme.surface)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                                            .stroke(selectedSize == size ? .clear : Theme.hairline, lineWidth: 1)
                                    }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var quantityRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Adet")
                    .font(.sans(13, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text("Aynı ürün sepette birleşir")
                    .font(.sans(10))
                    .foregroundStyle(Theme.textTertiary)
            }

            Spacer()

            QuantityStepper(
                quantity: quantity,
                onDecrement: {
                    if quantity > 1 { quantity -= 1 }
                },
                onIncrement: {
                    quantity += 1
                }
            )
        }
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            OverlineLabel(text: "Ürün Hikâyesi")
            Text(product.description)
                .font(.sans(14))
                .foregroundStyle(Theme.textSecondary)
                .lineSpacing(5)
        }
    }

    private var arSection: some View {
        Button {
            showAR = true
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Theme.violet.opacity(0.18))
                        .frame(width: 44, height: 44)

                    Image(systemName: "arkit")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(Theme.violetBright)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("AR'da Gör")
                        .font(.sans(14, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("Kendi evinizde, gerçek ölçeğinde inceleyin")
                        .font(.sans(11))
                        .foregroundStyle(Theme.textSecondary)
                }

                Spacer()

                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
            }
            .padding(14)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Theme.surface)
                    .overlay {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Theme.violet.opacity(0.35), lineWidth: 1)
                    }
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("openARButton")
    }

    private var highlightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            OverlineLabel(text: "Detaylar")

            VStack(alignment: .leading, spacing: 10) {
                ForEach(product.highlights, id: \.self) { highlight in
                    HStack(alignment: .top, spacing: 10) {
                        Rectangle()
                            .fill(Theme.champagne)
                            .frame(width: 4, height: 4)
                            .rotationEffect(.degrees(45))
                            .padding(.top, 6)

                        Text(highlight)
                            .font(.sans(13))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var reviewsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                OverlineLabel(text: "Değerlendirmeler")

                Spacer()

                Button {
                    showReviewSheet = true
                } label: {
                    Text("Yorum Yaz")
                        .font(.sans(11, weight: .semibold))
                        .foregroundStyle(Theme.champagne)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background {
                            Capsule().stroke(Theme.champagne.opacity(0.4), lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
            }

            if reviewSummary.count > 0 {
                SurfaceCard {
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(String(format: "%.1f", reviewSummary.average))
                                .font(.display(38, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)

                            RatingStars(rating: reviewSummary.average, size: 11)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 3) {
                            Text("\(reviewSummary.count)")
                                .font(.sans(16, weight: .semibold))
                                .foregroundStyle(Theme.champagne)
                            Text("değerlendirme")
                                .font(.sans(10))
                                .foregroundStyle(Theme.textTertiary)
                        }
                    }
                }

                ForEach(Array(productReviews.prefix(2))) { review in
                    ReviewRow(review: review)
                }

                if productReviews.count > 2 {
                    Text("\(productReviews.count - 2) değerlendirme daha")
                        .font(.sans(10))
                        .foregroundStyle(Theme.textTertiary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 2)
                }
            } else {
                Text("Bu ürün için henüz yorum yok. İlk yorumu siz yazın.")
                    .font(.sans(12))
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.vertical, 4)
            }
        }
    }

    private var deliveryCard: some View {
        SurfaceCard {
            VStack(spacing: 14) {
                deliveryRow(
                    symbol: "shippingbox",
                    title: "Ücretsiz kargo",
                    detail: "2–4 iş günü içinde kapınızda"
                )

                Hairline()

                deliveryRow(
                    symbol: "arrow.uturn.backward",
                    title: "30 gün içinde iade",
                    detail: "Etiketi sökülmemiş parçalarda geçerli"
                )
            }
        }
    }

    private func deliveryRow(symbol: String, title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .light))
                .foregroundStyle(Theme.champagne)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.sans(12, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(detail)
                    .font(.sans(10))
                    .foregroundStyle(Theme.textTertiary)
            }

            Spacer()
        }
    }

    // MARK: - Alt bar

    private var bottomBar: some View {
        VStack(spacing: 0) {
            Hairline()

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("TOPLAM")
                        .font(.overline(8))
                        .tracking(1.6)
                        .foregroundStyle(Theme.textSecondary)

                    PriceLabel(price: product.price * quantity, size: 18)
                }

                Button {
                    app.addToCart(product, size: selectedSize, quantity: quantity)
                    quantity = 1
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "bag.badge.plus")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Sepete Ekle")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("addToCartButton")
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

// MARK: - Navigasyon

extension View {
    func withProductDestination() -> some View {
        navigationDestination(for: Product.self) { product in
            ProductDetailView(product: product)
        }
    }
}
