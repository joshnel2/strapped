import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var appState: AppState
    @Binding var showLogin: Bool

    @State private var email = ""
    @State private var password = ""

    var body: some View {
        ScrollView {
            VStack(spacing: StrappedSpacing.lg) {
                Spacer().frame(height: StrappedSpacing.xxl)

                // Logo
                GlowingLogo(size: 80)
                    .padding(.bottom, StrappedSpacing.sm)

                Text("Welcome Back")
                    .font(StrappedFont.title)
                    .foregroundColor(.strappedWhite)

                Text("Sign in to start earning")
                    .font(StrappedFont.body)
                    .foregroundColor(.strappedGray)

                Spacer().frame(height: StrappedSpacing.md)

                // Form
                VStack(spacing: StrappedSpacing.md) {
                    StrappedTextField(
                        placeholder: "Email address",
                        text: $email,
                        icon: "envelope",
                        keyboardType: .emailAddress,
                        autocapitalization: .never
                    )

                    StrappedTextField(
                        placeholder: "Password",
                        text: $password,
                        icon: "lock",
                        isSecure: true,
                        autocapitalization: .never
                    )

                    HStack {
                        Spacer()
                        Button("Forgot Password?") {
                            // TODO: Forgot password flow
                        }
                        .font(StrappedFont.subheadline)
                        .foregroundColor(.strappedGreen)
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)

                Spacer().frame(height: StrappedSpacing.md)

                // Login button
                StrappedButton(
                    title: "Sign In",
                    icon: "arrow.right",
                    isLoading: authViewModel.isLoading,
                    isDisabled: email.isEmpty || password.isEmpty
                ) {
                    Task {
                        await authViewModel.login(email: email, password: password)
                        if authViewModel.isAuthenticated {
                            appState.determineFlow(for: authViewModel.currentUser)
                        }
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)

                // Divider
                HStack {
                    Rectangle()
                        .fill(Color.strappedGray.opacity(0.3))
                        .frame(height: 1)
                    Text("or")
                        .font(StrappedFont.footnote)
                        .foregroundColor(.strappedGray)
                    Rectangle()
                        .fill(Color.strappedGray.opacity(0.3))
                        .frame(height: 1)
                }
                .padding(.horizontal, StrappedSpacing.lg)

                // Social login
                StrappedButton(
                    title: "Continue with Apple",
                    icon: "apple.logo",
                    style: .secondary
                ) {
                    // Apple Sign In
                }
                .padding(.horizontal, StrappedSpacing.lg)

                Spacer().frame(height: StrappedSpacing.lg)

                // Switch to Register
                HStack(spacing: StrappedSpacing.xs) {
                    Text("Don't have an account?")
                        .font(StrappedFont.subheadline)
                        .foregroundColor(.strappedGray)

                    Button("Sign Up") {
                        showLogin = false
                    }
                    .font(StrappedFont.semibold(15))
                    .foregroundColor(.strappedGreen)
                }

                Spacer()
            }
        }
        .onTapGesture { hideKeyboard() }
    }
}
