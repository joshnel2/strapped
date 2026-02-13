import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    var color: Color = .strappedGreen

    var body: some View {
        VStack(alignment: .leading, spacing: StrappedSpacing.sm) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
                Spacer()
            }

            Text(value)
                .font(StrappedFont.title2)
                .foregroundColor(.strappedWhite)

            Text(title)
                .font(StrappedFont.caption)
                .foregroundColor(.strappedGray)
        }
        .padding(StrappedSpacing.md)
        .background(Color.strappedCardBg)
        .cornerRadius(StrappedRadius.lg)
    }
}
