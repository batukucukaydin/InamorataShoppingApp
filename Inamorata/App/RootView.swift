import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app

    private let hidesStatusBar = ProcessInfo.processInfo.arguments.contains("-hide-status-bar")
    private let skipsSplash = ProcessInfo.processInfo.arguments.contains("-skip-splash")

    @State private var showSplash = true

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

            if showSplash {
                SplashView()
                    .transition(.opacity)
                    .zIndex(20)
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
        .statusBarHidden(hidesStatusBar || showSplash)
        .onAppear {
            guard showSplash else { return }

            guard !skipsSplash else {
                showSplash = false
                return
            }

            Task { @MainActor in
                try? await Task.sleep(for: .seconds(1.6))
                withAnimation(.easeInOut(duration: 0.5)) {
                    showSplash = false
                }
            }
        }
    }
}
