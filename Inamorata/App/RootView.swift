import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app

    private let hidesStatusBar = ProcessInfo.processInfo.arguments.contains("-hide-status-bar")

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            if app.auth.session == nil {
                AuthView()
                    .transition(.opacity)
            } else {
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: app.auth.session?.id)
        .overlay(alignment: .top) {
            if let message = app.toast {
                ToastBanner(message: message)
                    .padding(.horizontal, Theme.Space.page)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .allowsHitTesting(false)
                    .zIndex(10)
            }
        }
        .statusBarHidden(hidesStatusBar)
    }
}
