//
//  EmptyChallengeView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI

enum SetupRoute: Hashable {
    case create
    case join
    case invite(Challenge)
}

struct EmptyChallengeView: View {
    @Environment(AppStore.self) private var store
    @State private var path: [SetupRoute] = []
    
    var body: some View {
        NavigationStack(path: $path) {
            VStack(alignment: .leading, spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        Text("BOOKWORMS")
                            .font(.bwDisplay(20))
                            .foregroundStyle(.bwText)
                        
                        heroCard
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("BORA LER\nEM GRUPO?")
                                .font(.bwDisplay(28))
                                .foregroundStyle(.bwText)
                            Text("Você ainda não participa de um desafio. Crie o seu ou entre com o código da sua turma.")
                                .font(.bwBody())
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.top, 16)
                }
                
                VStack(spacing: 12) {
                    Button("Criar grupo") { path.append(.create) }
                        .buttonStyle(.bwPrimary)
                    Button("Entrar com código") { path.append(.join) }
                        .buttonStyle(.bwSecondary)
                }
            }
            .padding(24)
            .background(.bwBackground)
            .alert(
                "Convite inválido",
                isPresented: Binding(
                    get: { store.inviteErrorMessage != nil },
                    set: { if !$0 { store.inviteErrorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(store.inviteErrorMessage ?? "")
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SetupRoute.self) { route in
                switch route {
                case .create:
                    CreateChallengeView { challenge in
                        path.append(.invite(challenge))
                    }
                case .invite(let challenge):
                    InviteCreatedSuccessView(challenge: challenge) {
                        Task { await store.enterChallenge(challenge) }
                    }
                    .navigationBarBackButtonHidden()
                case .join:
                    JoinChallengeView {
                        path = [.create]
                    }
                }
            }
        }
    }
    
    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 40))
                .foregroundStyle(.bwYellow)
            
            Spacer(minLength: 24)
            
            Text("MAIS PÁGINAS.\nMAIS JUNTOS.")
                .font(.bwDisplay(26))
                .foregroundStyle(.white)
            
            Text("Toda boa história merece companhia.")
                .font(.bwBody(16))
                .foregroundStyle(.white.opacity(0.9))
        }
        .padding(24)
        .frame(maxWidth: .infinity, minHeight: 240, alignment: .leading)
        .background(.bwBlue, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

#Preview {
    EmptyChallengeView()
        .environment(AppStore.preview)
}
