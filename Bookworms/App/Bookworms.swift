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
                case .offline:
                    ContentUnavailableView {
                        Label("Sem conexão", systemImage: "wifi.slash")
                    } description: {
                        Text("Não conseguimos carregar seu desafio. Confira a internet e tente de novo.")
                    } actions: {
                        Button("Tentar de novo") {
                            Task { await store.bootstrap() }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.bwGreen)
                    }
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
