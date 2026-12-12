import SwiftUI

/// Inamorata'nın görsel dili: koyu, editoryal, butik.
enum Theme {

    // MARK: - Renkler

    static let background = Color(hex: 0x0E0A16)
    static let backgroundDeep = Color(hex: 0x08060D)
    static let surface = Color(hex: 0x171022)
    static let surfaceRaised = Color(hex: 0x201730)
    static let porcelain = Color(hex: 0xF3EDE3)

    static let textPrimary = Color(hex: 0xF6F1E9)
    static let textSecondary = Color(hex: 0xAA9DBD)
    static let textTertiary = Color(hex: 0x726684)

    static let violet = Color(hex: 0x6E4BB5)
    static let violetBright = Color(hex: 0x9B7BE8)
    static let violetDeep = Color(hex: 0x361579)
    static let champagne = Color(hex: 0xD8C5A3)

    static let success = Color(hex: 0x8FBF9F)
    static let danger = Color(hex: 0xE08A8A)

    static let hairline = Color.white.opacity(0.09)

    // MARK: - Gradyanlar

    static let screenGradient = LinearGradient(
        colors: [Color(hex: 0x130D20), Color(hex: 0x0A0710)],
        startPoint: .top,
        endPoint: .bottom
    )

    static let violetGradient = LinearGradient(
        colors: [Color(hex: 0x7A57C9), Color(hex: 0x4A2F8F)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let champagneGradient = LinearGradient(
        colors: [Color(hex: 0xE7D9BF), Color(hex: 0xBFA87F)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: - Ölçüler

    enum Radius {
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 22
        static let xl: CGFloat = 28
    }

    enum Space {
        static let page: CGFloat = 20
        static let xs: CGFloat = 6
        static let s: CGFloat = 10
        static let m: CGFloat = 16
        static let l: CGFloat = 24
        static let xl: CGFloat = 34
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

extension String {
    /// Türkçe kurallara göre büyük harf: "sipariş" → "SİPARİŞ".
    var uppercasedTR: String {
        uppercased(with: Locale(identifier: "tr_TR"))
    }
}

extension Font {
    static func display(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    static func sans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }

    static func overline(_ size: CGFloat = 9) -> Font {
        .system(size: size, weight: .semibold)
    }
}
