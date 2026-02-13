import SwiftUI

struct StrappedButton: View {
    let title: String
    var icon: String? = nil
    var style: ButtonStyle = .primary
    var isLoading: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void

    enum ButtonStyle {
        case primary
        case secondary
        case outline
        case destructive
    }

    var body: some View {
        Button(action: {
            if !isLoading && !isDisabled {
                let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                impactFeedback.impactOccurred()
                action()
            }
        }) {
            HStack(spacing: StrappedSpacing.sm) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: textColor))
                        .scaleEffect(0.8)
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    Text(title)
                        .font(StrappedFont.semibold(17))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(backgroundColor)
            .foregroundColor(textColor)
            .cornerRadius(StrappedRadius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: StrappedRadius.lg)
                    .stroke(borderColor, lineWidth: style == .outline ? 2 : 0)
            )
            .opacity(isDisabled ? 0.5 : 1.0)
        }
        .disabled(isDisabled || isLoading)
    }

    private var backgroundColor: Color {
        switch style {
        case .primary: return Color.strappedGreen
        case .secondary: return Color.strappedDarkGray
        case .outline: return Color.clear
        case .destructive: return Color.strappedRed
        }
    }

    private var textColor: Color {
        switch style {
        case .primary: return Color.strappedBlack
        case .secondary: return Color.strappedWhite
        case .outline: return Color.strappedGreen
        case .destructive: return Color.strappedWhite
        }
    }

    private var borderColor: Color {
        switch style {
        case .outline: return Color.strappedGreen
        default: return Color.clear
        }
    }
}
