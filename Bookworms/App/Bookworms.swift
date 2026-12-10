import SwiftUI

@main
struct BookWormsApp: App {
    @State private var store = AppStore(service: CloudKitBookwormsService())

    var body: some Scene {
        WindowGroup {
            Group {
                switch store.route {
                case .loading:
                    ProgressView("Carregando...")
                case .onboarding:
                    OnboardingView()
                case .noChallenge:
                    EmptyChallengeView()
                case .main:
                    MainTabView()
                }
            }
            .environment(store)
            .task { await store.bootstrap() }
            .onOpenURL { url in
                Task { await store.handleIncomingURL(url) }
            }
        }
    }
}
