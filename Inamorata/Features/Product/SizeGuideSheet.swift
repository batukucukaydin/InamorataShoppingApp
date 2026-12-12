import SwiftUI

struct SizeGuideSheet: View {
    let product: Product

    @Environment(\.dismiss) private var dismiss

    private var isShoe: Bool {
        product.sizes.count > 1 && product.sizes.allSatisfy { Int($0) != nil }
    }

    var body: some View {
        ZStack {
            ScreenBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header

                    if isShoe {
                        table(
                            title: "Ayakkabı",
                            columns: ["Beden", "Ayak (cm)"],
                            rows: [
                                ["39", "24,5"],
                                ["40", "25,0"],
                                ["41", "26,0"],
                                ["42", "26,5"],
                                ["43", "27,5"],
                                ["44", "28,0"]
                            ]
                        )
                    } else if product.hasSizeChoice {
                        table(
                            title: "Giyim",
                            columns: ["Beden", "Göğüs (cm)"],
                            rows: [
                                ["XS", "82–86"],
                                ["S", "86–90"],
                                ["M", "90–94"],
                                ["L", "94–100"],
                                ["XL", "100–106"]
                            ]
                        )
                    } else {
                        oneSizeNote
                    }

                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "ruler")
                            .font(.system(size: 11, weight: .medium))
                        Text("Ölçüler cm cinsindendir ve ürün kesimine göre 1–2 cm fark gösterebilir. Aradığınız bedeni bulamazsanız bize yazın.")
                            .font(.sans(10))
                            .lineSpacing(3)
                    }
                    .foregroundStyle(Theme.textTertiary)
                }
                .padding(Theme.Space.page)
                .padding(.bottom, 20)
            }
            .scrollIndicators(.hidden)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 5) {
                OverlineLabel(text: "Beden Rehberi")
                Text("Doğru beden")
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

    private func table(
        title: String,
        columns: [String],
        rows: [[String]]
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            OverlineLabel(text: title)

            VStack(spacing: 0) {
                HStack {
                    ForEach(Array(columns.enumerated()), id: \.offset) { index, column in
                        Text(column.uppercasedTR)
                            .font(.overline(8))
                            .tracking(1.2)
                            .foregroundStyle(Theme.textTertiary)
                            .frame(maxWidth: .infinity, alignment: index == 0 ? .leading : .trailing)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 11)

                Hairline()

                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    HStack {
                        ForEach(Array(row.enumerated()), id: \.offset) { cellIndex, value in
                            Text(value)
                                .font(.sans(12, weight: cellIndex == 0 ? .semibold : .regular))
                                .foregroundStyle(cellIndex == 0 ? Theme.textPrimary : Theme.textSecondary)
                                .frame(maxWidth: .infinity, alignment: cellIndex == 0 ? .leading : .trailing)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)

                    if index < rows.count - 1 {
                        Hairline().padding(.leading, 14)
                    }
                }
            }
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

    private var oneSizeNote: some View {
        SurfaceCard {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.system(size: 16, weight: .light))
                    .foregroundStyle(Theme.champagne)

                VStack(alignment: .leading, spacing: 5) {
                    Text("Tek beden")
                        .font(.sans(13, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("Bu parça tek beden olarak tasarlandı; ölçüleri ürün açıklamasında ve görsellerinde bulabilirsiniz.")
                        .font(.sans(11))
                        .foregroundStyle(Theme.textSecondary)
                        .lineSpacing(3)
                }
            }
        }
    }
}
