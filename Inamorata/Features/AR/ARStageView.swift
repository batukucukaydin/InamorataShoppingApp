import SwiftUI
import ARKit

struct ARStageView: View {
    let product: Product

    @Environment(\.dismiss) private var dismiss

    @State private var isPlaced = false
    @State private var resetToken = 0

    private var isSupported: Bool {
        ARWorldTrackingConfiguration.isSupported
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if isSupported {
                ARStageRepresentable(
                    product: product,
                    isPlaced: $isPlaced,
                    resetToken: resetToken
                )
                .ignoresSafeArea()
            } else {
                ARSimulatorFallback(product: product)
                    .ignoresSafeArea()
            }

            VStack(spacing: 0) {
                topBar
                Spacer()
                if isSupported {
                    bottomHint
                }
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden(true)
    }

    private var topBar: some View {
        HStack {
            GlassIconButton(symbol: "xmark") {
                dismiss()
            }
            .accessibilityLabel("Kapat")
            .accessibilityIdentifier("closeARButton")

            Spacer()

            VStack(spacing: 2) {
                Text(product.name)
                    .font(.sans(12, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)

                Text("AR VİTRİN")
                    .font(.overline(7))
                    .tracking(1.8)
                    .foregroundStyle(Theme.champagne)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay {
                Capsule().stroke(Color.white.opacity(0.1), lineWidth: 1)
            }

            Spacer()

            if isPlaced {
                GlassIconButton(symbol: "arrow.counterclockwise") {
                    resetToken += 1
                }
                .accessibilityLabel("Yeniden yerleştir")
            } else {
                Color.clear
                    .frame(width: 42, height: 42)
            }
        }
        .padding(.horizontal, Theme.Space.page)
        .padding(.top, 10)
    }

    private var bottomHint: some View {
        VStack(spacing: 9) {
            HStack(spacing: 8) {
                Image(systemName: isPlaced ? "hand.draw" : "square.dashed")
                    .font(.system(size: 13, weight: .medium))

                Text(
                    isPlaced
                    ? "Sürükleyerek döndür · Pinch ile boyutlandır"
                    : "Vitrini yerleştirmek için zemine dokun"
                )
                .font(.sans(12, weight: .medium))
            }
            .foregroundStyle(Theme.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay {
                Capsule().stroke(Color.white.opacity(0.12), lineWidth: 1)
            }

            if isPlaced {
                Text("Başka bir noktaya dokunarak yeniden yerleştirebilirsin.")
                    .font(.sans(10))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .padding(.bottom, 30)
        .animation(.easeInOut(duration: 0.25), value: isPlaced)
    }
}

// MARK: - Simülatör önizlemesi

private struct ARSimulatorFallback: View {
    let product: Product

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x241833), Color(hex: 0x0A0710)],
                startPoint: .top,
                endPoint: .bottom
            )

            DamaskPattern(opacity: 0.07)

            VStack(spacing: 0) {
                Spacer(minLength: 90)

                ZStack {
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [Theme.violet.opacity(0.5), .clear],
                                center: .center,
                                startRadius: 10,
                                endRadius: 200
                            )
                        )
                        .frame(width: 390, height: 170)
                        .blur(radius: 26)
                        .offset(y: 160)

                    RemoteImage(url: product.imageURL)
                        .frame(width: 230, height: 292)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(Theme.champagne.opacity(0.55), lineWidth: 2)
                        }
                        .shadow(color: .black.opacity(0.65), radius: 32, y: 26)

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: 0x33244A), Color(hex: 0x150E20)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 220, height: 30)
                        .overlay {
                            Capsule().stroke(Theme.hairline, lineWidth: 1)
                        }
                        .offset(y: 158)
                }
                .frame(height: 400)

                VStack(spacing: 9) {
                    OverlineLabel(text: "AR Vitrin")

                    Text("Evinizde deneyin")
                        .font(.display(28, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)

                    Text("Bu bir simülatör önizlemesi. Gerçek cihazda kameranızı açıp ürünü odanıza yerleştirebilirsiniz.")
                        .font(.sans(12))
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .frame(maxWidth: 300)
                        .padding(.top, 2)
                }

                Spacer(minLength: 40)
            }
            .padding(.horizontal, Theme.Space.page)
        }
    }
}
