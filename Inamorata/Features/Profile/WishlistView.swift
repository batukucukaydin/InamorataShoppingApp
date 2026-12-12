import SwiftUI

struct WishlistView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss

    private var products: [Product] {
        app.wishlistedProducts()
    }

    var body: some View {
        ZStack {
            ScreenBackground()

            VStack(spacing: 0) {
                topBar

                if products.isEmpty {
                    EmptyStateView(
                        symbol: "heart",
                        title: "Henüz favoriniz yok",
                        message: "Beğendiğiniz parçaları kalp ikonuyla işaretleyin; hepsi burada sizi beklesin.",
                        actionTitle: "Koleksiyonu Keşfet",
                        action: {
                            dismiss()
                            app.selectedTab = .home
                        }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            Text("\(products.count) PARÇA")
                                .font(.overline(8))
                                .tracking(1.8)
                                .foregroundStyle(Theme.textTertiary)
                                .padding(.horizontal, Theme.Space.page)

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
                            .padding(.horizontal, Theme.Space.page)
                        }
                        .padding(.bottom, 30)
                    }
                    .scrollIndicators(.hidden)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .withProductDestination()
    }

    private var topBar: some View {
        HStack {
            GlassIconButton(symbol: "chevron.left") { dismiss() }
                .accessibilityLabel("Geri")

            Spacer()

            VStack(spacing: 3) {
                OverlineLabel(text: "Koleksiyon")
                Text("Favoriler")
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
