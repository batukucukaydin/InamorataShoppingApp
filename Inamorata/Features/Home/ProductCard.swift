import SwiftUI

struct ProductCard: View {
    let product: Product
    @Environment(AppModel.self) private var app

    private var reviewSummary: ReviewSummary {
        app.reviews.summary(for: product.id)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .topTrailing) {
                NavigationLink(value: product) {
                    RemoteImage(url: product.imageURL)
                        .frame(height: 218)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)

                FavoriteButton(
                    isFavorite: app.wishlist.contains(product.id),
                    size: 33
                ) {
                    app.toggleWishlist(product)
                }
                .padding(9)
            }
            .overlay(alignment: .topLeading) {
                if product.isNew {
                    Text("YENİ")
                        .font(.overline(7))
                        .tracking(1.5)
                        .foregroundStyle(Theme.backgroundDeep)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(Theme.champagne))
                        .padding(9)
                }
            }
            .overlay(alignment: .bottomLeading) {
                if reviewSummary.count > 0 {
                    RatingBadge(summary: reviewSummary)
                        .padding(9)
                }
            }

            NavigationLink(value: product) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(product.name)
                        .font(.display(17, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)

                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        PriceLabel(
                            price: product.price,
                            oldPrice: product.originalPrice,
                            size: 12.5
                        )

                        Spacer(minLength: 0)

                        Text(product.category.title.uppercasedTR)
                            .font(.overline(7))
                            .tracking(1.1)
                            .foregroundStyle(Theme.textTertiary)
                            .lineLimit(1)
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .padding(10)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Theme.surface)
                .overlay {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Theme.hairline, lineWidth: 1)
                }
        }
        .shadow(color: .black.opacity(0.18), radius: 12, y: 6)
    }
}

struct NewArrivalCard: View {
    let product: Product
    @Environment(AppModel.self) private var app

    private var reviewSummary: ReviewSummary {
        app.reviews.summary(for: product.id)
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            NavigationLink(value: product) {
                RemoteImage(url: product.imageURL)
                    .frame(height: 330)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    .overlay {
                        LinearGradient(
                            colors: [.clear, .clear, .black.opacity(0.88)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    }
                    .overlay(alignment: .bottomLeading) {
                        VStack(alignment: .leading, spacing: 7) {
                            OverlineLabel(text: product.category.title)
                            Text(product.name)
                                .font(.display(25, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                                .lineLimit(1)

                            HStack(spacing: 8) {
                                PriceLabel(
                                    price: product.price,
                                    oldPrice: product.originalPrice,
                                    size: 12
                                )

                                if reviewSummary.count > 0 {
                                    RatingBadge(summary: reviewSummary)
                                }
                            }
                        }
                        .padding(20)
                    }
            }
            .buttonStyle(.plain)

            FavoriteButton(
                isFavorite: app.wishlist.contains(product.id),
                size: 34
            ) {
                app.toggleWishlist(product)
            }
            .padding(12)
        }
        .frame(width: 248, height: 330)
        .shadow(color: .black.opacity(0.25), radius: 18, y: 10)
    }
}
