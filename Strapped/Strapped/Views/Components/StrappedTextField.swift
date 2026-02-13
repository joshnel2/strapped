import SwiftUI

struct StrappedTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences

    @State private var isSecureVisible = false
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: StrappedSpacing.md) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(isFocused ? .strappedGreen : .strappedGray)
                    .frame(width: 24)
            }

            if isSecure && !isSecureVisible {
                SecureField(placeholder, text: $text)
                    .font(StrappedFont.body)
                    .foregroundColor(.strappedWhite)
                    .focused($isFocused)
                    .textInputAutocapitalization(autocapitalization)
            } else {
                TextField(placeholder, text: $text)
                    .font(StrappedFont.body)
                    .foregroundColor(.strappedWhite)
                    .keyboardType(keyboardType)
                    .focused($isFocused)
                    .textInputAutocapitalization(autocapitalization)
            }

            if isSecure {
                Button(action: { isSecureVisible.toggle() }) {
                    Image(systemName: isSecureVisible ? "eye.slash" : "eye")
                        .font(.system(size: 16))
                        .foregroundColor(.strappedGray)
                }
            }
        }
        .padding(.horizontal, StrappedSpacing.md)
        .frame(height: 56)
        .background(Color.strappedDarkGray)
        .cornerRadius(StrappedRadius.md)
        .overlay(
            RoundedRectangle(cornerRadius: StrappedRadius.md)
                .stroke(isFocused ? Color.strappedGreen : Color.clear, lineWidth: 2)
        )
    }
}
