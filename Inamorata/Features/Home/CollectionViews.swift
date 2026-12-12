import SwiftUI

// MARK: - Koleksiyon kartı

struct CollectionCard: View {
    let collection: EditorialCollection

    var body: some View {
        NavigationLink(value: collection) {
            ZStack(alignment: .bottomLeading) {
                RemoteImage(url: collection.imageURL)
                    .frame(width: 268, height: 340)

                LinearGradient(
                    colors: [.clear, .black.opacity(0.2), .black.opacity(0.88)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 7) {
                    OverlineLabel(text: "Editoryal")

                    Text(collection.title)
                        .font(.display(25, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(2)

                    Text(collection.subtitle)
                        .font(.sans(11))
                        .foregroundStyle(Theme.textSecondary)
                        .lineLimit(1)

                    HStack(spacing: 6) {
                        Text("Keşfet")
                            .font(.sans(11, weight: .semibold))
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .foregroundStyle(Theme.champagne)
                    .padding(.top, 5)
                }
                .padding(18)
            }
            .frame(width: 268, height: 340)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Theme.hairline, lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.25), radius: 16, y: 10)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("collection-\(collection.id)")
    }
}

// MARK: - Koleksiyon detayı

struct CollectionDetailView: View {
    let collection: EditorialCollection

    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss

    private var products: [Product] {
        app.products(in: collection)
    }

    var body: some View {
        ZStack {
            ScreenBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    hero

                    VStack(alignment: .leading, spacing: 28) {
                        noteSection
                        productsSection
                    }
                    .padding(.horizontal, Theme.Space.page)
                    .padding(.top, 24)
                    .padding(.bottom, 38)
                }
            }
            .scrollIndicators(.hidden)
            .ignoresSafeArea(edges: .top)
        }
        .overlay(alignment: .top) {
            ZStack(alignment: .top) {
                LinearGradient(
                    colors: [Theme.background.opacity(0.9), .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 130)
                .allowsHitTesting(false)

                HStack {
                    GlassIconButton(symbol: "chevron.left") {
                        dismiss()
                    }
                    .accessibilityLabel("Geri")

                    Spacer()
                }
                .padding(.horizontal, Theme.Space.page)
                .padding(.top, 4)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
    }

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            RemoteImage(url: collection.imageURL)
                .frame(height: 470)
                .frame(maxWidth: .infinity)

            DamaskPattern(opacity: 0.1)
                .frame(width: 260, height: 260)
                .mask(
                    RadialGradient(
                        colors: [.white, .clear],
                        center: .topTrailing,
                        startRadius: 10,
                        endRadius: 230
                    )
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)

            LinearGradient(
                colors: [.clear, Theme.background.opacity(0.4), Theme.background],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 10) {
                OverlineLabel(text: "Editoryal Seçki")
                Text(collection.title)
                    .font(.display(38, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                Text(collection.subtitle)
                    .font(.sans(12))
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(Theme.Space.page)
        }
        .frame(height: 470)
        .clipped()
    }

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            OverlineLabel(text: "Editörün Notu")

            Text(collection.note)
                .font(.display(18, weight: .regular))
                .italic()
                .foregroundStyle(Theme.textSecondary)
                .lineSpacing(6)
        }
    }

    private var productsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(
                overline: "Koleksiyon",
                title: "\(products.count) parça"
            )

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 13),
                    GridItem(.flexible(), spacing: 13)
                ],
                spacing: 20
            ) {
                ForEach(products) { product in
                    ProductCard(product: product)
                }
            }
        }
    }
}

// MARK: - Navigasyon

extension View {
    func withCollectionDestination() -> some View {
        navigationDestination(for: EditorialCollection.self) { collection in
            CollectionDetailView(collection: collection)
        }
    }
}
