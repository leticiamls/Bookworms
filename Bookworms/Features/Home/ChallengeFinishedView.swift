//
//  ChallengeFinishedView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 11/12/26.
//
import SwiftUI

struct ChallengeFinishedView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var isLeaving = false
    @State private var errorMessage: String?

    var body: some View {
        let ranking = store.leaderboard

        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Text("DESAFIO ENCERRADO").bwEyebrow()
                        Text(store.activeChallenge?.title.uppercased() ?? "")
                            .font(.bwDisplay(26))
                            .multilineTextAlignment(.center)
                    }

                    if let winner = ranking.first {
                        VStack(spacing: 8) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 36))
                                .foregroundStyle(.bwYellow)
                            UserAvatarView(user: winner.user, size: 120)
                            Text(winner.user.name)
                                .font(.bwBold(22))
                            Text("\(winner.totalPages) páginas")
                                .font(.bwDisplay(20))
                                .foregroundStyle(.bwPink)
                        }
                    }

                    if let me = store.currentUserStats {
                        Text("Você ficou em \(me.rank)º lugar com \(me.totalPages) páginas.")
                            .font(.bwBody())
                            .multilineTextAlignment(.center)
                    }

                    VStack(spacing: 8) {
                        ForEach(ranking.dropFirst().prefix(4)) { stats in
                            HStack(spacing: 12) {
                                Text("\(stats.rank)º").font(.bwBold()).frame(width: 32)
                                UserAvatarView(user: stats.user, size: 36)
                                Text(stats.user.name).font(.bwBody()).lineLimit(1)
                                Spacer()
                                Text("\(stats.totalPages) pág.").font(.bwBold(15))
                            }
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground),
                                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }

                    if let errorMessage {
                        Text(errorMessage).font(.bwBody(14)).foregroundStyle(.red)
                    }
                }
                .padding(.top, 32)
            }

            VStack(spacing: 12) {
                Button(action: startNew) {
                    if isLeaving { ProgressView().tint(.white) } else { Text("Começar novo desafio") }
                }
                .buttonStyle(.bwPrimary)
                .disabled(isLeaving)

                Button("Ver o feed") { dismiss() }
                    .buttonStyle(.bwSecondary)
            }
        }
        .padding(24)
        .background(.bwBackground)
    }

    private func startNew() {
        isLeaving = true
        errorMessage = nil
        Task {
            do {
                try await store.leaveChallenge()
            } catch {
                errorMessage = error.localizedDescription
                isLeaving = false
            }
        }
    }
}

#Preview {
    ChallengeFinishedView()
        .environment(AppStore.preview)
}
