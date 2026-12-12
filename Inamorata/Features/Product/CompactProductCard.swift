import SwiftUI

// MARK: - Kompakt ürün kartı

struct CompactProductCard: View {
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            NavigationLink(value: product) {
                RemoteImage(url: product.imageURL)
                    .frame(width: 150, height: 185)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)

            Text(product.name)
                .font(.display(14, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)

            PriceLabel(price: product.price, size: 11)
        }
        .frame(width: 150)
    }
}

// MARK: - İlgili ürünler

struct RelatedProductsRail: View {
    let product: Product

    @Environment(AppModel.self) private var app

    private var related: [Product] {
        Array(
            app.products
                .filter { $0.category == product.category && $0.id != product.id }
                .prefix(6)
        )
    }

    var body: some View {
        if !related.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                OverlineLabel(text: "Bunları da Beğenebilirsiniz")

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(related) { item in
                            CompactProductCard(product: item)
                        }
                    }
                }
            }
        }
    }
}
