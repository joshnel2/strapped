import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var appState: AppState
    @Binding var showLogin: Bool

    @State private var fullName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var agreedToTerms = false

    private var isFormValid: Bool {
        !fullName.isEmpty &&
        !email.isEmpty &&
        !phone.isEmpty &&
        !password.isEmpty &&
        password == confirmPassword &&
        password.count >= 8 &&
        agreedToTerms
    }

    var body: some View {
        ScrollView {
            VStack(spacing: StrappedSpacing.lg) {
                Spacer().frame(height: StrappedSpacing.xl)

                // Header
                VStack(spacing: StrappedSpacing.sm) {
                    Text("Create Account")
                        .font(StrappedFont.title)
                        .foregroundColor(.strappedWhite)

                    Text("Join the Strapped community")
                        .font(StrappedFont.body)
                        .foregroundColor(.strappedGray)
                }

                Spacer().frame(height: StrappedSpacing.sm)

                // Form
                VStack(spacing: StrappedSpacing.md) {
                    StrappedTextField(
                        placeholder: "Full Name",
                        text: $fullName,
                        icon: "person",
                        autocapitalization: .words
                    )

                    StrappedTextField(
                        placeholder: "Email address",
                        text: $email,
                        icon: "envelope",
                        keyboardType: .emailAddress,
                        autocapitalization: .never
                    )

                    StrappedTextField(
                        placeholder: "Phone number",
                        text: $phone,
                        icon: "phone",
                        keyboardType: .phonePad
                    )

                    StrappedTextField(
                        placeholder: "Password (min 8 characters)",
                        text: $password,
                        icon: "lock",
                        isSecure: true,
                        autocapitalization: .never
                    )

                    StrappedTextField(
                        placeholder: "Confirm password",
                        text: $confirmPassword,
                        icon: "lock.rotation",
                        isSecure: true,
                        autocapitalization: .never
                    )

                    // Password match indicator
                    if !confirmPassword.isEmpty {
                        HStack(spacing: StrappedSpacing.xs) {
                            Image(systemName: password == confirmPassword ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(password == confirmPassword ? .strappedGreen : .strappedRed)
                                .font(.system(size: 14))
                            Text(password == confirmPassword ? "Passwords match" : "Passwords don't match")
                                .font(StrappedFont.footnote)
                                .foregroundColor(password == confirmPassword ? .strappedGreen : .strappedRed)
                            Spacer()
                        }
                    }

                    // Terms
                    HStack(alignment: .top, spacing: StrappedSpacing.sm) {
                        Button(action: { agreedToTerms.toggle() }) {
                            Image(systemName: agreedToTerms ? "checkmark.square.fill" : "square")
                                .font(.system(size: 22))
                                .foregroundColor(agreedToTerms ? .strappedGreen : .strappedGray)
                        }

                        Text("I agree to the Terms of Service and Privacy Policy")
                            .font(StrappedFont.footnote)
                            .foregroundColor(.strappedGray)
                            .lineLimit(2)
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)

                Spacer().frame(height: StrappedSpacing.md)

                // Register button
                StrappedButton(
                    title: "Create Account",
                    icon: "person.badge.plus",
                    isLoading: authViewModel.isLoading,
                    isDisabled: !isFormValid
                ) {
                    Task {
                        await authViewModel.register(
                            fullName: fullName,
                            email: email,
                            phone: phone,
                            password: password
                        )
                        if authViewModel.isAuthenticated {
                            appState.determineFlow(for: authViewModel.currentUser)
                        }
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)

                Spacer().frame(height: StrappedSpacing.lg)

                // Switch to Login
                HStack(spacing: StrappedSpacing.xs) {
                    Text("Already have an account?")
                        .font(StrappedFont.subheadline)
                        .foregroundColor(.strappedGray)

                    Button("Sign In") {
                        showLogin = true
                    }
                    .font(StrappedFont.semibold(15))
                    .foregroundColor(.strappedGreen)
                }

                Spacer().frame(height: StrappedSpacing.xxl)
            }
        }
        .onTapGesture { hideKeyboard() }
    }
}
