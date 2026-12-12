import SwiftUI
import UIKit

// MARK: - Marka işareti

/// Markanın dört yapraklı damask motifinden türetilmiş işareti.
struct QuatrefoilShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()

        let center = CGPoint(x: rect.midX, y: rect.midY)
        let petalRadius = rect.width * 0.23
        let distance = rect.width * 0.155

        for angle in stride(from: 0.0, to: Double.pi * 2, by: Double.pi / 2) {
            let petalCenter = CGPoint(
                x: center.x + CGFloat(cos(angle)) * distance,
                y: center.y + CGFloat(sin(angle)) * distance
            )
            path.addEllipse(
                in: CGRect(
                    x: petalCenter.x - petalRadius,
                    y: petalCenter.y - petalRadius,
                    width: petalRadius * 2,
                    height: petalRadius * 2
                )
            )
        }

        let diamond = rect.width * 0.145
        path.move(to: CGPoint(x: center.x, y: center.y - diamond))
        path.addLine(to: CGPoint(x: center.x + diamond, y: center.y))
        path.addLine(to: CGPoint(x: center.x, y: center.y + diamond))
        path.addLine(to: CGPoint(x: center.x - diamond, y: center.y))
        path.closeSubpath()

        return path
    }
}

struct BrandMark: View {
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.champagne.opacity(0.38), lineWidth: max(0.75, size * 0.008))

            QuatrefoilShape()
                .fill(
                    LinearGradient(
                        colors: [
                            Theme.champagne,
                            Theme.champagne.opacity(0.55)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .padding(size * 0.22)

            Rectangle()
                .fill(Theme.background)
                .frame(width: size * 0.1, height: size * 0.1)
                .rotationEffect(.degrees(45))

            Circle()
                .stroke(Theme.champagne.opacity(0.2), lineWidth: max(0.5, size * 0.006))
                .padding(size * 0.31)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Kelime markası

struct Wordmark: View {
    var height: CGFloat = 24
    var tint: Color = Theme.textPrimary

    var body: some View {
        Text("INAMORATA")
            .font(.display(height * 0.78, weight: .medium))
            .tracking(height * 0.23)
            .foregroundStyle(tint)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .accessibilityLabel("Inamorata")
    }
}

struct BrandLockup: View {
    var markSize: CGFloat = 56
    var wordmarkHeight: CGFloat = 24
    var showsTagline = true

    var body: some View {
        VStack(spacing: 13) {
            BrandMark(size: markSize)

            Wordmark(height: wordmarkHeight)

            if showsTagline {
                Text("ATELIER · İSTANBUL")
                    .font(.overline(8))
                    .tracking(3)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }
}

// MARK: - Açılış ekranı

struct SplashView: View {
    @State private var appeared = false
    @State private var lineWidth: CGFloat = 0

    var body: some View {
        ZStack {
            ScreenBackground(showPattern: true)

            VStack(spacing: 18) {
                BrandMark(size: 96)
                    .scaleEffect(appeared ? 1 : 0.86)
                    .opacity(appeared ? 1 : 0)

                Wordmark(height: 30)
                    .offset(y: appeared ? 0 : 8)
                    .opacity(appeared ? 1 : 0)

                Text("ATELIER · İSTANBUL")
                    .font(.overline(8))
                    .tracking(3.4)
                    .foregroundStyle(Theme.textSecondary)
                    .opacity(appeared ? 1 : 0)

                Rectangle()
                    .fill(Theme.champagneGradient)
                    .frame(width: lineWidth, height: 1)
                    .padding(.top, 8)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.65)) {
                appeared = true
            }
            withAnimation(.easeInOut(duration: 0.9).delay(0.35)) {
                lineWidth = 64
            }
        }
    }
}
