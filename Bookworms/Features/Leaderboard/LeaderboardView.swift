//
//  Leaderboard.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//

import SwiftUI

struct LeaderboardView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        let ranking = store.leaderboard

        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    PodiumView(top3: Array(ranking.prefix(3)))

                    LazyVStack(spacing: 10) {
                        ForEach(ranking.dropFirst(3)) { stats in
                            LeaderboardRow(stats: stats)
                        }
                    }
                }
                .padding()
            }
            .contentMargins(.bottom, 80, for: .scrollContent)
            .background(.bwBackground)
            .navigationTitle("Ranking")
        }
    }
}

// MARK: - Pódio

private struct PodiumView: View {
    let top3: [ParticipantStats]

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            slot(rank: 2, height: 110)
            slot(rank: 1, height: 150)
            slot(rank: 3, height: 85)
        }
        .padding(16)
        .background(.bwBlue, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    @ViewBuilder
    private func slot(rank: Int, height: CGFloat) -> some View {
        let stats = top3.first { $0.rank == rank }

        VStack(spacing: 6) {
            if let stats {
                UserAvatarView(user: stats.user, size: rank == 1 ? 64 : 52)

                Text(firstName(of: stats.user))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text("\(stats.totalPages) pág.")
                    .font(.caption2.weight(.bold).monospacedDigit())
                    .foregroundStyle(.bwBlue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.white, in: Capsule())
            }

            Text("\(rank)")
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background(
                    Color.bwYellow.opacity(stats == nil ? 0.35 : 1),
                    in: UnevenRoundedRectangle(topLeadingRadius: 12, topTrailingRadius: 12)
                )
        }
        .frame(maxWidth: .infinity)
    }

    private func firstName(of user: User) -> String {
        user.name.split(separator: " ").first.map(String.init) ?? user.name
    }
}

// MARK: - Linha (4º em diante)

private struct LeaderboardRow: View {
    let stats: ParticipantStats

    var body: some View {
        HStack(spacing: 12) {
            Text("\(stats.rank)º")
                .font(.headline.monospacedDigit())
                .frame(width: 36)

            UserAvatarView(user: stats.user, size: 40)

            Text(stats.user.name)
                .font(.headline)
                .lineLimit(1)

            Spacer()

            Text("\(stats.totalPages) pág.")
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(.bwGreen)
        }
        .padding(12)
        .background(.bwCard, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - Previews

#Preview("2 participantes") {
    LeaderboardView()
        .environment(AppStore.preview)
}

#Preview("Grupo grande") {
    let store = AppStore.preview
    let names = ["Lucas Rocha", "Camila Souza", "Chico Alves", "Joelma Reis", "Carlos Lima"]
    for (index, name) in names.enumerated() {
        let user = User(id: UUID(), name: name)
        store.activeChallenge?.members.append(user)
        store.checkIns.append(CheckIn(
            id: UUID(), challengeID: store.activeChallenge!.id, userID: user.id,
            bookTitle: "Livro", pagesRead: (index + 1) * 15, quote: nil,
            photoData: nil, createdAt: .now
        ))
    }
    return LeaderboardView()
        .environment(store)
}
