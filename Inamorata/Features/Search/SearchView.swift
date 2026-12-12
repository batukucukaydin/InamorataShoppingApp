import SwiftUI

struct SearchView: View {
    @Environment(AppModel.self) private var app

    @State private var query = ""
    @State private var debouncedQuery = ""
    @State private var category: ProductCategory?
    @State private var sort: SortOption = .featured
    @State private var filter = ProductFilter()
    @State private var showFilters = false

    private enum SortOption: String, CaseIterable, Identifiable {
        case featured = "Önerilen"
        case priceLow = "Fiyat: Artan"
        case priceHigh = "Fiyat: Azalan"
        case newest = "Yeni Önce"

        var id: String { rawValue }
    }

    private let popularSearches = ["Bomber", "Parfüm", "Kulaklık", "Sandalye", "Saat"]

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header
                        InaSearchField(text: $query)
                            .padding(.horizontal, Theme.Space.page)

                        if query.isEmpty {
                            popular
                        }

                        categoryRail
                        resultsHeader
                        resultsGrid
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 110)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.interactively)
            }
            .toolbar(.hidden, for: .navigationBar)
            .withProductDestination()
            .sheet(isPresented: $showFilters) {
                FilterSheet(
                    filter: $filter,
                    availableSizes: availableSizes,
                    resultCount: { products(matching: $0).count }
                )
            }
        }
        .task(id: query) {
            try? await Task.sleep(for: .milliseconds(200))
            guard !Task.isCancelled else { return }
            debouncedQuery = query
        }
    }

    // MARK: - Parçalar

    private var header: some View {
        VStack(alignment: .leading, spacing: 7) {
            OverlineLabel(text: "Keşfet")
            Text("Aradığınız parça")
                .font(.display(30, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
        }
        .padding(.horizontal, Theme.Space.page)
    }

    private var popular: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("POPÜLER ARAMALAR")
                .font(.overline(8))
                .tracking(1.8)
                .foregroundStyle(Theme.textTertiary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(popularSearches, id: \.self) { term in
                        Button {
                            query = term
                        } label: {
                            Text(term)
                                .font(.sans(11, weight: .medium))
                                .foregroundStyle(Theme.textSecondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background {
                                    Capsule()
                                        .fill(Theme.surface)
                                        .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, Theme.Space.page)
    }

    private var categoryRail: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 9) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { category = nil }
                } label: {
                    FilterChip(title: "Tümü", isSelected: category == nil)
                }
                .buttonStyle(.plain)

                ForEach(ProductCategory.allCases) { item in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            category = category == item ? nil : item
                        }
                    } label: {
                        FilterChip(
                            title: item.title,
                            symbol: item.symbol,
                            isSelected: category == item
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Theme.Space.page)
        }
    }

    private var resultsHeader: some View {
        HStack(spacing: 8) {
            Text("\(results.count) PARÇA")
                .font(.overline(8))
                .tracking(1.8)
                .foregroundStyle(Theme.textTertiary)

            Spacer()

            Button {
                showFilters = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 10, weight: .semibold))

                    Text("Filtre")
                        .font(.sans(11, weight: .medium))

                    if filter.isActive {
                        Text("\(filter.activeCount)")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(Theme.backgroundDeep)
                            .frame(width: 15, height: 15)
                            .background(Circle().fill(Theme.champagne))
                    }
                }
                .foregroundStyle(filter.isActive ? Theme.backgroundDeep : Theme.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background {
                    Capsule()
                        .fill(filter.isActive ? Theme.champagne : Theme.surface)
                        .overlay {
                            if !filter.isActive {
                                Capsule().stroke(Theme.hairline, lineWidth: 1)
                            }
                        }
                }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("filterButton")

            Menu {
                Picker("Sırala", selection: $sort) {
                    ForEach(SortOption.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(sort.rawValue)
                        .font(.sans(11, weight: .medium))
                    Image(systemName: "chevron.down")
                        .font(.system(size: 9, weight: .bold))
                }
                .foregroundStyle(Theme.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background {
                    Capsule()
                        .fill(Theme.surface)
                        .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
                }
            }
        }
        .padding(.horizontal, Theme.Space.page)
    }

    @ViewBuilder
    private var resultsGrid: some View {
        if results.isEmpty {
            EmptyStateView(
                symbol: "magnifyingglass",
                title: "Bu izi bulamadık",
                message: "Aramanızla eşleşen bir parça yok. Filtreleri temizleyip tekrar deneyin.",
                actionTitle: "Filtreleri Temizle",
                action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        query = ""
                        debouncedQuery = ""
                        category = nil
                        sort = .featured
                        filter.clear()
                    }
                }
            )
            .padding(.top, 30)
        } else {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 13),
                    GridItem(.flexible(), spacing: 13)
                ],
                spacing: 20
            ) {
                ForEach(results) { product in
                    ProductCard(product: product)
                }
            }
            .padding(.horizontal, Theme.Space.page)
        }
    }

    // MARK: - Veri

    private var availableSizes: [String] {
        let present = Set(app.products.flatMap(\.sizes))
        let preferred = [
            "XS", "S", "M", "L", "XL",
            "39", "40", "41", "42", "43", "44",
            "50 ml", "100 ml"
        ]

        return preferred.filter { present.contains($0) }
    }

    private var results: [Product] {
        products(matching: filter)
    }

    private func products(matching filter: ProductFilter) -> [Product] {
        var items = app.products

        if let category {
            items = items.filter { $0.category == category }
        }

        let term = debouncedQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if !term.isEmpty {
            items = items.filter { product in
                let haystack = [
                    product.name,
                    product.subtitle,
                    product.category.title
                ].joined(separator: " ")

                return haystack.localizedCaseInsensitiveContains(term)
            }
        }

        items = items.filter { filter.matches($0) }

        switch sort {
        case .featured:
            break
        case .priceLow:
            items.sort { $0.price < $1.price }
        case .priceHigh:
            items.sort { $0.price > $1.price }
        case .newest:
            items.sort { lhs, rhs in
                if lhs.isNew != rhs.isNew { return lhs.isNew }
                return lhs.name < rhs.name
            }
        }

        return items
    }
}
