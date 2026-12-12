import SwiftUI

// MARK: - Yıldızlar

struct RatingStars: View {
    let rating: Double
    var size: CGFloat = 10

    var body: some View {
        HStack(spacing: max(1, size * 0.16)) {
            ForEach(0..<5, id: \.self) { index in
                let fraction = min(max(rating - Double(index), 0), 1)

                ZStack {
                    Image(systemName: "star")
                        .foregroundStyle(Theme.textTertiary.opacity(0.45))

                    Image(systemName: "star.fill")
                        .foregroundStyle(Theme.champagne)
                        .mask(alignment: .leading) {
                            GeometryReader { proxy in
                                Rectangle()
                                    .frame(width: proxy.size.width * fraction)
                            }
                        }
                }
                .font(.system(size: size, weight: .medium))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(String(format: "%.1f", rating)) yıldız")
    }
}

struct RatingBadge: View {
    let summary: ReviewSummary

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "star.fill")
                .font(.system(size: 7, weight: .bold))
                .foregroundStyle(Theme.champagne)

            Text(String(format: "%.1f", summary.average))
                .font(.sans(9, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 4)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay {
            Capsule().stroke(Color.white.opacity(0.12), lineWidth: 1)
        }
        .accessibilityLabel("\(String(format: "%.1f", summary.average)) yıldız, \(summary.count) değerlendirme")
    }
}

// MARK: - Yorum satırı

struct ReviewRow: View {
    let review: ProductReview

    private var initials: String {
        let letters = review.author
            .split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
        return String(letters).uppercasedTR
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Theme.violet.opacity(0.18))
                        .frame(width: 32, height: 32)

                    Text(initials)
                        .font(.display(11, weight: .medium))
                        .foregroundStyle(Theme.champagne)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(review.author)
                        .font(.sans(12, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)

                    Text(Formatters.date(review.date))
                        .font(.sans(9))
                        .foregroundStyle(Theme.textTertiary)
                }

                Spacer()

                RatingStars(rating: Double(review.rating), size: 8)
            }

            Text(review.comment)
                .font(.sans(12))
                .foregroundStyle(Theme.textSecondary)
                .lineSpacing(4)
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
    }
}

// MARK: - Yorum yazma

struct ReviewSheet: View {
    let product: Product

    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss

    @State private var rating = 5
    @State private var comment = ""
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            ScreenBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    VStack(alignment: .leading, spacing: 12) {
                        OverlineLabel(text: "Puanınız")

                        HStack(spacing: 10) {
                            ForEach(1...5, id: \.self) { star in
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        rating = star
                                    }
                                } label: {
                                    Image(systemName: star <= rating ? "star.fill" : "star")
                                        .font(.system(size: 28, weight: .light))
                                        .foregroundStyle(star <= rating ? Theme.champagne : Theme.textTertiary)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("\(star) yıldız")
                            }

                            Spacer()

                            Text("\(rating)/5")
                                .font(.sans(12, weight: .medium))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        OverlineLabel(text: "Yorumunuz")

                        TextEditor(text: $comment)
                            .font(.sans(14))
                            .foregroundStyle(Theme.textPrimary)
                            .scrollContentBackground(.hidden)
                            .padding(10)
                            .frame(height: 160)
                            .background {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Theme.surface)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .stroke(Theme.hairline, lineWidth: 1)
                                    }
                            }
                            .overlay(alignment: .topLeading) {
                                if comment.isEmpty {
                                    Text("Ürünle ilgili deneyiminizi paylaşın…")
                                        .font(.sans(14))
                                        .foregroundStyle(Theme.textTertiary)
                                        .padding(.horizontal, 15)
                                        .padding(.vertical, 18)
                                        .allowsHitTesting(false)
                                }
                            }

                        HStack {
                            if let errorMessage {
                                Text(errorMessage)
                                    .font(.sans(10))
                                    .foregroundStyle(Theme.danger)
                            }

                            Spacer()

                            Text("\(comment.count) karakter")
                                .font(.sans(9))
                                .foregroundStyle(Theme.textTertiary)
                        }
                    }

                    Button("Değerlendirmeyi Gönder") {
                        submit()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                }
                .padding(Theme.Space.page)
                .padding(.bottom, 20)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 5) {
                OverlineLabel(text: "Deneyiminiz")
                Text("Yorum Yaz")
                    .font(.display(27, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                Text(product.name)
                    .font(.sans(11))
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()

            GlassIconButton(symbol: "xmark") {
                dismiss()
            }
            .accessibilityLabel("Kapat")
        }
    }

    private func submit() {
        let clean = comment.trimmingCharacters(in: .whitespacesAndNewlines)

        guard clean.count >= 10 else {
            withAnimation(.easeInOut(duration: 0.2)) {
                errorMessage = "Lütfen en az 10 karakterlik bir yorum yazın."
            }
            return
        }

        app.reviews.addReview(
            productID: product.id,
            author: app.auth.session?.name ?? "Misafir",
            rating: rating,
            comment: clean
        )

        app.showToast("Değerlendirmeniz eklendi", symbol: "star.fill")
        dismiss()
    }
}
