import SwiftUI

struct RootView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            Color.strappedBlack.ignoresSafeArea()

            switch appState.currentFlow {
            case .splash:
                SplashView()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                if authViewModel.isAuthenticated {
                                    appState.determineFlow(for: authViewModel.currentUser)
                                } else {
                                    appState.currentFlow = .onboarding
                                }
                            }
                        }
                    }

            case .onboarding:
                OnboardingView()
                    .transition(.opacity)

            case .auth:
                AuthContainerView()
                    .transition(.move(edge: .trailing))

            case .verification:
                VerificationContainerView()
                    .transition(.move(edge: .trailing))

            case .main:
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: appState.currentFlow)
        .alert("Strapped", isPresented: $appState.showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(appState.alertMessage ?? "")
        }
    }
}
