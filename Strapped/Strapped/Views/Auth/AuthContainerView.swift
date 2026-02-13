import SwiftUI

struct AuthContainerView: View {
    @State private var showLogin = true

    var body: some View {
        ZStack {
            Color.strappedBlack.ignoresSafeArea()

            if showLogin {
                LoginView(showLogin: $showLogin)
                    .transition(.move(edge: .leading).combined(with: .opacity))
            } else {
                RegisterView(showLogin: $showLogin)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showLogin)
    }
}
