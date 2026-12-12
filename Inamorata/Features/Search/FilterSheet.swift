import SwiftUI

// MARK: - Filtre sayfası

struct FilterSheet: View {
    @Binding var filter: ProductFilter

    let availableSizes: [String]
    let resultCount: (ProductFilter) -> Int

    @Environment(\.dismiss) private var dismiss

    @State private var draft: ProductFilter

    init(
        filter: Binding<ProductFilter>,
        availableSizes: [String],
        resultCount: @escaping (ProductFilter) -> Int
    ) {
        _filter = filter
        self.availableSizes = availableSizes
        self.resultCount = resultCount
        _draft = State(initialValue: filter.wrappedValue)
    }

    var body: some View {
        ZStack {
            ScreenBackground()

            VStack(spacing: 0) {
                header

                ScrollView {
                    VStack(alignment: .leading, spacing: 28) {
                        priceSection
                        sizeSection
                        newSection
                    }
                    .padding(Theme.Space.page)
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                footer
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                OverlineLabel(text: "Keşfet")
                Text("Filtreler")
                    .font(.display(26, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
            }

            Spacer()

            Button("Temizle") {
                withAnimation(.easeInOut(duration: 0.2)) {
                    draft.clear()
                }
            }
            .font(.sans(12, weight: .medium))
            .foregroundStyle(Theme.textSecondary)
            .disabled(!draft.isActive)

            GlassIconButton(symbol: "xmark") {
                dismiss()
            }
            .accessibilityLabel("Kapat")
        }
        .padding(.horizontal, Theme.Space.page)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    private var priceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Fiyat Aralığı", symbol: "banknote")

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 128), spacing: 8)],
                alignment: .leading,
                spacing: 8
            ) {
                ForEach(PriceBand.allCases) { band in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            draft.priceBand = draft.priceBand == band ? nil : band
                        }
                    } label: {
                        FilterChip(
                            title: band.title,
                            isSelected: draft.priceBand == band
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var sizeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Beden", symbol: "ruler")

            if availableSizes.isEmpty {
                Text("Bu katalogda seçilebilir beden bulunmuyor.")
                    .font(.sans(11))
                    .foregroundStyle(Theme.textTertiary)
            } else {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 56), spacing: 8)],
                    alignment: .leading,
                    spacing: 8
                ) {
                    ForEach(availableSizes, id: \.self) { size in
                        Button {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                if draft.sizes.contains(size) {
                                    draft.sizes.remove(size)
                                } else {
                                    draft.sizes.insert(size)
                                }
                            }
                        } label: {
                            Text(size)
                                .font(.sans(11, weight: .medium))
                                .foregroundStyle(draft.sizes.contains(size) ? Theme.backgroundDeep : Theme.textSecondary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 38)
                                .background {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(draft.sizes.contains(size) ? Theme.champagne : Theme.surface)
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .stroke(draft.sizes.contains(size) ? .clear : Theme.hairline, lineWidth: 1)
                                        }
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var newSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Yenilik", symbol: "sparkles")

            Toggle(isOn: $draft.onlyNew) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Sadece yeni gelenler")
                        .font(.sans(13, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)
                    Text("Bu sezon atölyeye katılan parçalar")
                        .font(.sans(10))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            .tint(Theme.champagne)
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

    private func sectionTitle(_ title: String, symbol: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.champagne)

            Text(title.uppercasedTR)
                .font(.overline(8))
                .tracking(1.8)
                .foregroundStyle(Theme.textSecondary)
        }
    }

    private var footer: some View {
        VStack(spacing: 0) {
            Hairline()

            Button {
                filter = draft
                dismiss()
            } label: {
                Text("\(resultCount(draft)) parçayı göster")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, Theme.Space.page)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
        .background {
            Theme.background.ignoresSafeArea()
        }
    }
}
