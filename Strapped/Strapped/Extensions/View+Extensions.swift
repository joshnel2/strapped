import SwiftUI

extension View {
    func strappedCard() -> some View {
        self
            .padding(StrappedSpacing.md)
            .background(Color.strappedCardBg)
            .cornerRadius(StrappedRadius.lg)
    }

    func strappedShadow() -> some View {
        self.shadow(color: Color.strappedGreen.opacity(0.15), radius: 12, x: 0, y: 4)
    }

    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
