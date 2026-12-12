import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            ScreenBackground(showPattern: true)

            ScrollView {
                VStack(spacing: 26) {
                    HStack {
                        Spacer()
                        GlassIconButton(symbol: "xmark") { dismiss() }
                    }

                    BrandLockup(markSize: 58, wordmarkHeight: 25)
                        .padding(.top, 4)

                    VStack(spacing: 10) {
                        OverlineLabel(text: "Atelier Inamorata · Est. 2024")

                        Text("Karanlıkta parlayan\nbir gardırop.")
                            .font(.display(28, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(2)

                        Text("Inamorata, İstanbul'da doğan küratörlü bir butik. Her sezon az sayıda parça seçiyor, onları sizin evinize taşıyacak bir hikâyeyle sunuyoruz.")
                            .font(.sans(13))
                            .foregroundStyle(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(5)
                            .padding(.top, 4)
                    }

                    VStack(spacing: 14) {
                        featureRow(
                            symbol: "arkit",
                            title: "Artırılmış gerçeklik",
                            detail: "Parçaları kameranızla evinize yerleştirin, gerçek ölçekte inceleyin."
                        )

                        Hairline()

                        featureRow(
                            symbol: "sparkles",
                            title: "Küratörlü seçki",
                            detail: "Her sezon, atölyeden özenle seçilmiş sınırlı sayıda parça."
                        )

                        Hairline()

                        featureRow(
                            symbol: "leaf",
                            title: "Sakin üretim",
                            detail: "Uzun ömürlü kumaşlar, küçük partiler ve şeffaf tedarik."
                        )
                    }
                    .padding(18)
                    .background {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(Theme.surface)
                            .overlay {
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .stroke(Theme.hairline, lineWidth: 1)
                            }
                    }

                    VStack(spacing: 6) {
                        Text("SÜRÜM 3.0 (DEMO)")
                            .font(.overline(8))
                            .tracking(2)
                            .foregroundStyle(Theme.champagne)

                        Text("SwiftUI · iOS 17+ · Demo katalog\nTasarım ve geliştirme: Batuhan Küçükaydın")
                            .font(.sans(10))
                            .foregroundStyle(Theme.textTertiary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                    }
                    .padding(.top, 6)
                }
                .padding(Theme.Space.page)
                .padding(.bottom, 26)
            }
            .scrollIndicators(.hidden)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
    }

    private func featureRow(symbol: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .light))
                .foregroundStyle(Theme.champagne)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.sans(13, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)

                Text(detail)
                    .font(.sans(11))
                    .foregroundStyle(Theme.textSecondary)
                    .lineSpacing(3)
            }

            Spacer()
        }
    }
}
