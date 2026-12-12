import SwiftUI
import UIKit

// MARK: - Marka

struct Wordmark: View {
    var height: CGFloat = 26

    var body: some View {
        Image("Logo")
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .accessibilityLabel("Inamorata")
    }
}

struct OverlineLabel: View {
    let text: String
    var tint: Color = Theme.champagne

    var body: some View {
        Text(text.uppercasedTR)
            .font(.overline())
            .tracking(2.2)
            .foregroundStyle(tint)
    }
}

// MARK: - Zemin

struct ScreenBackground: View {
    var showPattern = false

    var body: some View {
        ZStack {
            Theme.screenGradient

            if showPattern {
                DamaskPattern(opacity: 0.055)
                    .mask(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.35), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }

            RadialGradient(
                colors: [Theme.violet.opacity(0.16), .clear],
                center: .top,
                startRadius: 20,
                endRadius: 480
            )
        }
        .ignoresSafeArea()
    }
}

struct Hairline: View {
    var body: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(height: 1)
    }
}

struct SurfaceCard<Content: View>: View {
    var padding: CGFloat = 18
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
                    .fill(Theme.surface)
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
                            .stroke(Theme.hairline, lineWidth: 1)
                    }
            }
    }
}

// MARK: - Butonlar

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.sans(16, weight: .semibold))
            .foregroundStyle(Theme.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background {
                RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                    .fill(Theme.violetGradient)
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                            .stroke(Color.white.opacity(0.16), lineWidth: 1)
                    }
            }
            .opacity(isEnabled ? 1 : 0.38)
            .shadow(
                color: Theme.violet.opacity(configuration.isPressed ? 0.15 : 0.4),
                radius: configuration.isPressed ? 8 : 22,
                y: configuration.isPressed ? 3 : 12
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.75), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.sans(15, weight: .medium))
            .foregroundStyle(Theme.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background {
                RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                    .fill(Theme.surface)
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                            .stroke(Theme.hairline, lineWidth: 1)
                    }
            }
            .opacity(isEnabled ? 1 : 0.4)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

struct GlassIconButton: View {
    let symbol: String
    var size: CGFloat = 42
    var tint: Color = Theme.textPrimary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size * 0.37, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: size, height: size)
                .background(.ultraThinMaterial, in: Circle())
                .overlay {
                    Circle().stroke(Color.white.opacity(0.12), lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }
}

struct FavoriteButton: View {
    let isFavorite: Bool
    var size: CGFloat = 36
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundStyle(isFavorite ? Theme.violetBright : Theme.textPrimary)
                .frame(width: size, height: size)
                .background(.ultraThinMaterial, in: Circle())
                .overlay {
                    Circle().stroke(Color.white.opacity(0.12), lineWidth: 1)
                }
                .symbolEffect(.bounce, value: isFavorite)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isFavorite ? "Favorilerden çıkar" : "Favorilere ekle")
    }
}

// MARK: - Chips

struct FilterChip: View {
    let title: String
    var symbol: String?
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 6) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 11, weight: .semibold))
            }
            Text(title)
                .font(.sans(13, weight: .medium))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .foregroundStyle(isSelected ? Theme.backgroundDeep : Theme.textSecondary)
        .background {
            Capsule().fill(isSelected ? Theme.champagne : Theme.surface)
            if !isSelected {
                Capsule().stroke(Theme.hairline, lineWidth: 1)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

// MARK: - Başlıklar

struct SectionHeader: View {
    let overline: String
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            VStack(alignment: .leading, spacing: 6) {
                OverlineLabel(text: overline)
                Text(title)
                    .font(.display(27, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
            }

            Spacer()

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.sans(12, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
                    .underline()
            }
        }
    }
}

// MARK: - Fiyat

struct PriceLabel: View {
    let price: Int
    var oldPrice: Int?
    var size: CGFloat = 16

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(Formatters.price(price))
                .font(.sans(size, weight: .semibold))
                .foregroundStyle(Theme.champagne)

            if let oldPrice, oldPrice > price {
                Text(Formatters.price(oldPrice))
                    .font(.sans(size - 2, weight: .regular))
                    .foregroundStyle(Theme.textTertiary)
                    .strikethrough(true, color: Theme.textTertiary)
            }
        }
    }
}

// MARK: - Adet

struct QuantityStepper: View {
    let quantity: Int
    var compact = false
    let onDecrement: () -> Void
    let onIncrement: () -> Void

    var body: some View {
        HStack(spacing: compact ? 10 : 14) {
            stepButton("minus", action: onDecrement)

            Text("\(quantity)")
                .font(.sans(compact ? 13 : 15, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .frame(minWidth: 18)
                .contentTransition(.numericText())

            stepButton("plus", action: onIncrement)
        }
        .padding(.horizontal, compact ? 8 : 12)
        .padding(.vertical, compact ? 5 : 7)
        .background {
            Capsule().fill(Theme.surface)
            Capsule().stroke(Theme.hairline, lineWidth: 1)
        }
        .animation(.snappy(duration: 0.2), value: quantity)
    }

    private func stepButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 22, height: 22)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(symbol == "minus" ? "Azalt" : "Artır")
    }
}

// MARK: - Toast

struct ToastBanner: View {
    let message: ToastMessage

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: message.symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.champagne)

            Text(message.text)
                .font(.sans(13, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(2)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Theme.hairline, lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.35), radius: 18, y: 8)
        }
    }
}

// MARK: - Boş durum

struct EmptyStateView: View {
    let symbol: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Theme.surface)
                    .frame(width: 92, height: 92)

                Circle()
                    .stroke(Theme.champagne.opacity(0.22), lineWidth: 1)
                    .frame(width: 110, height: 110)

                Image(systemName: symbol)
                    .font(.system(size: 30, weight: .light))
                    .foregroundStyle(Theme.champagne)
            }

            VStack(spacing: 8) {
                Text(title)
                    .font(.display(25, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(.sans(13))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .frame(maxWidth: 280)
            }

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.sans(13, weight: .semibold))
                    .foregroundStyle(Theme.champagne)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background {
                        Capsule().stroke(Theme.champagne.opacity(0.4), lineWidth: 1)
                    }
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}
