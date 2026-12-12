import SwiftUI
import UIKit

struct InamorataField: View {
    let label: String
    let placeholder: String
    var symbol: String?
    @Binding var text: String
    var isSecure = false
    var keyboard: UIKeyboardType = .default
    var contentType: UITextContentType?
    var autocapitalization: TextInputAutocapitalization = .never
    var error: String?

    @FocusState private var focused: Bool
    @State private var reveal = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label.uppercasedTR)
                .font(.overline())
                .tracking(1.8)
                .foregroundStyle(error == nil ? Theme.textSecondary : Theme.danger)

            HStack(spacing: 12) {
                if let symbol {
                    Image(systemName: symbol)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(focused ? Theme.champagne : Theme.textTertiary)
                        .frame(width: 18)
                }

                Group {
                    if isSecure && !reveal {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                    }
                }
                .font(.sans(15))
                .foregroundStyle(Theme.textPrimary)
                .focused($focused)
                .keyboardType(keyboard)
                .textContentType(contentType)
                .textInputAutocapitalization(autocapitalization)
                .autocorrectionDisabled()

                if isSecure {
                    Button {
                        reveal.toggle()
                    } label: {
                        Image(systemName: reveal ? "eye.slash" : "eye")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textTertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Theme.surface)
                    .overlay {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(focused ? Theme.champagne.opacity(0.55) : Theme.hairline, lineWidth: 1)
                    }
            }

            if let error {
                Text(error)
                    .font(.sans(11))
                    .foregroundStyle(Theme.danger)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: focused)
    }
}

struct InaSearchField: View {
    @Binding var text: String
    var placeholder = "Ürün, kategori veya parça ara"

    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(focused ? Theme.champagne : Theme.textTertiary)

            TextField(placeholder, text: $text)
                .font(.sans(15))
                .foregroundStyle(Theme.textPrimary)
                .focused($focused)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .onSubmit { focused = false }

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.textTertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Aramayı temizle")
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.surface)
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(focused ? Theme.champagne.opacity(0.55) : Theme.hairline, lineWidth: 1)
                }
        }
        .animation(.easeInOut(duration: 0.2), value: focused)
        .animation(.easeInOut(duration: 0.15), value: text.isEmpty)
    }
}
