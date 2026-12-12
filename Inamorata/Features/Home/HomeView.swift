import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var app
    @State private var selectedCategory: ProductCategory?

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 30) {
                        header
                        hero
                        categoryRail
                        collectionsRail
                        newArrivals
                        recentlyViewedSection
                        catalogue
                        quote
                        footer
                    }
                    .padding(.top, 6)
                    .padding(.bottom, 120)
                }
                .scrollIndicators(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
            .withProductDestination()
            .withCollectionDestination()
        }
    }

    // MARK: - Üst bar

    private var header: some View {
        HStack(spacing: 10) {
            BrandMark(size: 30)
            Wordmark(height: 17)

            Spacer()

            Button {
                app.selectedTab = .cart
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bag")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)
                        .frame(width: 42, height: 42)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay {
                            Circle().stroke(Color.white.opacity(0.1), lineWidth: 1)
                        }

                    if app.cart.itemCount > 0 {
                        Text("\(app.cart.itemCount)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Theme.backgroundDeep)
                            .frame(width: 17, height: 17)
                            .background(Circle().fill(Theme.champagne))
                            .offset(x: 2, y: -2)
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Sepete git")
        }
        .padding(.horizontal, Theme.Space.page)
    }

    // MARK: - Hero

    private var hero: some View {
        let product = app.featuredProduct

        return NavigationLink(value: product) {
            ZStack(alignment: .bottomLeading) {
                RemoteImage(url: product.imageURL)
                    .frame(height: 410)
                    .frame(maxWidth: .infinity)

                DamaskPattern(opacity: 0.14)
                    .frame(width: 280, height: 280)
                    .mask(
                        RadialGradient(
                            colors: [.white, .clear],
                            center: .topTrailing,
                            startRadius: 10,
                            endRadius: 250
                        )
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)

                LinearGradient(
                    colors: [
                        .clear,
                        Theme.background.opacity(0.35),
                        Theme.background.opacity(0.96)
                    ],
                    startPoint: .center,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 12) {
                    OverlineLabel(text: "Yeni Sezon · Atelier")

                    Text(product.name)
                        .font(.display(40, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(2)

                    HStack(spacing: 12) {
                        PriceLabel(
                            price: product.price,
                            oldPrice: product.originalPrice,
                            size: 14
                        )

                        Text("·")
                            .foregroundStyle(Theme.textTertiary)

                        Text(product.subtitle)
                            .font(.sans(11))
                            .foregroundStyle(Theme.textSecondary)
                            .lineLimit(1)
                    }

                    HStack(spacing: 8) {
                        Text("Koleksiyonu Keşfet")
                            .font(.sans(13, weight: .semibold))
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundStyle(Theme.backgroundDeep)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Theme.champagne))
                    .padding(.top, 8)
                }
                .padding(24)
            }
            .frame(height: 410)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.xl, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.xl, style: .continuous)
                    .stroke(Theme.hairline, lineWidth: 1)
            }
            .padding(.horizontal, Theme.Space.page)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("featuredProduct")
    }

    // MARK: - Kategoriler

    private var categoryRail: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 9) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedCategory = nil
                    }
                } label: {
                    FilterChip(title: "Tümü", isSelected: selectedCategory == nil)
                }
                .buttonStyle(.plain)

                ForEach(ProductCategory.allCases) { category in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedCategory = selectedCategory == category ? nil : category
                        }
                    } label: {
                        FilterChip(
                            title: category.title,
                            symbol: category.symbol,
                            isSelected: selectedCategory == category
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Theme.Space.page)
        }
    }

    // MARK: - Editoryal seçkiler

    private var collectionsRail: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(
                overline: "Seçkiler",
                title: "Editoryal"
            )
            .padding(.horizontal, Theme.Space.page)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(app.collections) { collection in
                        CollectionCard(collection: collection)
                    }
                }
                .padding(.horizontal, Theme.Space.page)
            }
        }
    }

    // MARK: - Yeni gelenler

    private var newArrivals: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(
                overline: "Atölyeden",
                title: "Yeni Gelenler",
                actionTitle: "Tümü",
                action: { app.selectedTab = .search }
            )
            .padding(.horizontal, Theme.Space.page)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(app.newArrivals) { product in
                        NewArrivalCard(product: product)
                    }
                }
                .padding(.horizontal, Theme.Space.page)
            }
        }
    }

    // MARK: - Son baktıklarınız

    @ViewBuilder
    private var recentlyViewedSection: some View {
        if !app.recentlyViewedProducts.isEmpty {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(
                    overline: "Sizin İçin",
                    title: "Son Baktıklarınız"
                )
                .padding(.horizontal, Theme.Space.page)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(app.recentlyViewedProducts) { product in
                            CompactProductCard(product: product)
                        }
                    }
                    .padding(.horizontal, Theme.Space.page)
                }
            }
        }
    }

    // MARK: - Katalog

    private var catalogue: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(
                overline: "Koleksiyon",
                title: selectedCategory?.title ?? "Tüm Parçalar"
            )
            .padding(.horizontal, Theme.Space.page)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 13),
                    GridItem(.flexible(), spacing: 13)
                ],
                spacing: 20
            ) {
                ForEach(filteredProducts) { product in
                    ProductCard(product: product)
                }
            }
            .padding(.horizontal, Theme.Space.page)
            .animation(.easeInOut(duration: 0.25), value: selectedCategory)
        }
    }

    private var filteredProducts: [Product] {
        guard let selectedCategory else { return app.products }
        return app.products.filter { $0.category == selectedCategory }
    }

    // MARK: - Editoryal alıntı

    private var quote: some View {
        VStack(spacing: 16) {
            Hairline()
                .padding(.horizontal, 70)
                .padding(.bottom, 8)

            BrandMark(size: 28)

            Text("“Zarafet, azın sanatıdır.”")
                .font(.display(26, weight: .medium))
                .italic()
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)

            Text("INAMORATA ATELIER")
                .font(.overline(7))
                .tracking(2.8)
                .foregroundStyle(Theme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }

    // MARK: - Alt imza

    private var footer: some View {
        VStack(spacing: 10) {
            Hairline()
                .padding(.bottom, 10)

            Wordmark(height: 20)
                .opacity(0.45)

            Text("Küratörlü parçalar · İstanbul")
                .font(.sans(10))
                .foregroundStyle(Theme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Space.page)
        .padding(.top, 8)
    }
}
