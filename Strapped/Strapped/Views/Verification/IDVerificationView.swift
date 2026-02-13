import SwiftUI

struct IDVerificationView: View {
    @ObservedObject var verificationVM: VerificationViewModel
    let onComplete: () -> Void

    @State private var selectedIDType: IDType = .driversLicense
    @State private var frontCaptured = false
    @State private var backCaptured = false
    @State private var showImagePicker = false
    @State private var capturingSide: IDSide = .front

    enum IDType: String, CaseIterable {
        case driversLicense = "Driver's License"
        case passport = "Passport"
        case stateID = "State ID"
        case nationalID = "National ID"
    }

    enum IDSide {
        case front
        case back
    }

    var body: some View {
        ScrollView {
            VStack(spacing: StrappedSpacing.lg) {
                // Header
                VStack(spacing: StrappedSpacing.sm) {
                    Text("Government ID")
                        .font(StrappedFont.title2)
                        .foregroundColor(.strappedWhite)

                    Text("Upload clear photos of your government-issued ID")
                        .font(StrappedFont.subheadline)
                        .foregroundColor(.strappedGray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, StrappedSpacing.lg)
                }
                .padding(.top, StrappedSpacing.lg)

                // ID Type selector
                VStack(alignment: .leading, spacing: StrappedSpacing.sm) {
                    Text("ID Type")
                        .font(StrappedFont.headline)
                        .foregroundColor(.strappedWhite)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: StrappedSpacing.sm) {
                            ForEach(IDType.allCases, id: \.self) { type in
                                Button(action: { selectedIDType = type }) {
                                    Text(type.rawValue)
                                        .font(StrappedFont.subheadline)
                                        .foregroundColor(selectedIDType == type ? .strappedBlack : .strappedWhite)
                                        .padding(.horizontal, StrappedSpacing.md)
                                        .padding(.vertical, StrappedSpacing.sm)
                                        .background(selectedIDType == type ? Color.strappedGreen : Color.strappedDarkGray)
                                        .cornerRadius(StrappedRadius.full)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)

                // Front of ID
                IDCaptureCard(
                    title: "Front of ID",
                    icon: "creditcard",
                    isCaptured: frontCaptured,
                    description: "Make sure all text is clearly visible"
                ) {
                    capturingSide = .front
                    // Simulate capture
                    withAnimation {
                        frontCaptured = true
                        verificationVM.idFrontData = Data()
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)

                // Back of ID (not needed for passport)
                if selectedIDType != .passport {
                    IDCaptureCard(
                        title: "Back of ID",
                        icon: "creditcard.fill",
                        isCaptured: backCaptured,
                        description: "Include barcode and all text"
                    ) {
                        capturingSide = .back
                        withAnimation {
                            backCaptured = true
                            verificationVM.idBackData = Data()
                        }
                    }
                    .padding(.horizontal, StrappedSpacing.lg)
                }

                Spacer().frame(height: StrappedSpacing.md)

                // Continue button
                StrappedButton(
                    title: "Continue",
                    icon: "arrow.right",
                    isDisabled: !frontCaptured || (!backCaptured && selectedIDType != .passport)
                ) {
                    verificationVM.idCaptured = true
                    verificationVM.idType = selectedIDType.rawValue
                    onComplete()
                }
                .padding(.horizontal, StrappedSpacing.lg)

                // Tips
                VStack(alignment: .leading, spacing: StrappedSpacing.sm) {
                    Text("Tips for a good photo:")
                        .font(StrappedFont.headline)
                        .foregroundColor(.strappedWhite)

                    TipRow(icon: "sun.max", text: "Use good lighting, avoid glare")
                    TipRow(icon: "crop", text: "Ensure the entire ID is visible")
                    TipRow(icon: "hand.raised", text: "Place on a flat, dark surface")
                    TipRow(icon: "eye", text: "Text should be readable")
                }
                .padding(StrappedSpacing.md)
                .background(Color.strappedDarkGray)
                .cornerRadius(StrappedRadius.lg)
                .padding(.horizontal, StrappedSpacing.lg)

                Spacer().frame(height: StrappedSpacing.xxl)
            }
        }
    }
}

struct IDCaptureCard: View {
    let title: String
    let icon: String
    let isCaptured: Bool
    let description: String
    let onCapture: () -> Void

    var body: some View {
        Button(action: onCapture) {
            HStack(spacing: StrappedSpacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: StrappedRadius.md)
                        .fill(isCaptured ? Color.strappedGreen.opacity(0.15) : Color.strappedDarkGray)
                        .frame(width: 80, height: 56)

                    Image(systemName: isCaptured ? "checkmark.circle.fill" : icon)
                        .font(.system(size: 24))
                        .foregroundColor(isCaptured ? .strappedGreen : .strappedGray)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(StrappedFont.headline)
                        .foregroundColor(.strappedWhite)

                    Text(isCaptured ? "Captured ✓" : description)
                        .font(StrappedFont.footnote)
                        .foregroundColor(isCaptured ? .strappedGreen : .strappedGray)
                }

                Spacer()

                Image(systemName: isCaptured ? "checkmark.circle.fill" : "camera")
                    .foregroundColor(isCaptured ? .strappedGreen : .strappedGray)
            }
            .padding(StrappedSpacing.md)
            .background(Color.strappedCardBg)
            .cornerRadius(StrappedRadius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: StrappedRadius.lg)
                    .stroke(isCaptured ? Color.strappedGreen.opacity(0.5) : Color.clear, lineWidth: 1)
            )
        }
    }
}

struct TipRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: StrappedSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.strappedGreen)
                .frame(width: 20)
            Text(text)
                .font(StrappedFont.footnote)
                .foregroundColor(.strappedGray)
        }
    }
}
