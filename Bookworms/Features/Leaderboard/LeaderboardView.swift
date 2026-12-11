//
//  Leaderboard.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI

struct LeaderboardView: View {
    @Environment(AppStore.self) private var store
    @State private var selectedUser: User?
    
    var body: some View {
        let ranking = store.leaderboard

        ScrollView {
            VStack(spacing: -28) {
                VStack(spacing: 24) {
                    Text("LEADERBOARD")
                        .font(.custom("DelaGothicOne-Regular", size: 40, relativeTo: .largeTitle))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .padding(.horizontal, 20)

                    PodiumView(top3: Array(ranking.prefix(3))) { selectedUser = $0 }
                }
                .padding(.top, 16)
                .frame(maxWidth: .infinity)
                .background(.bwBlue)

                LazyVStack(spacing: 12) {
                    ForEach(ranking.dropFirst(3)) { stats in
                        LeaderboardRow(stats: stats)
                            .contentShape(Rectangle())
                            .onTapGesture { selectedUser = stats.user }                    }
                }
                .padding(.horizontal, 30)
                .padding(.top, 24)
                .frame(maxWidth: .infinity, minHeight: 400, alignment: .top)
                .background(
                    Color(.bwBackground),
                    in: UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
                )
            }
        }
        .refreshable { await store.refresh() }
        .task { await store.refresh() }
        .sheet(item: $selectedUser) { user in
            ProfileView(user: user)
                .presentationDragIndicator(.visible)
        }
        .contentMargins(.bottom, 80, for: .scrollContent)
        .background {
            VStack(spacing: 0) {
                Color.bwBlue
                Color(.bwBackground)
            }
            .ignoresSafeArea()
        }
    }
}

// MARK: - Pódio

private struct PodiumView: View {
    let top3: [ParticipantStats]
    let onSelect: (User) -> Void

    var body: some View {
        HStack(alignment: .bottom, spacing: 14) {
            slot(rank: 2, height: 163)
            slot(rank: 1, height: 208)
            slot(rank: 3, height: 118)
        }
        .padding(.horizontal, 20)
    }

    @ViewBuilder
    private func slot(rank: Int, height: CGFloat) -> some View {
        let stats = top3.first { $0.rank == rank }

        VStack(spacing: 4) {
            if let stats {
                UserAvatarView(user: stats.user, size: 46)

                Text(firstName(of: stats.user))
                    .font(.custom("Nunito-Bold", size: 20, relativeTo: .title3))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                PagesChip(pages: stats.totalPages)
                    .padding(.bottom, 10)
            }

            Text("\(rank)")
                .font(.custom("Nunito-Bold", size: 44, relativeTo: .largeTitle))
                .foregroundStyle(.white)
                .padding(.bottom, 28)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background(
                    Color.bwYellow.opacity(stats == nil ? 0.35 : 1),
                    in: UnevenRoundedRectangle(topLeadingRadius: 14, topTrailingRadius: 14, style: .continuous)
                )
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onTapGesture { if let stats { onSelect(stats.user) } }
    }

    private func firstName(of user: User) -> String {
        user.name.split(separator: " ").first.map(String.init) ?? user.name
    }
}

private struct PagesChip: View {
    let pages: Int

    var body: some View {
        Text("\(pages) \(pages == 1 ? "página" : "páginas")")
            .font(.custom("Nunito-Regular", size: 11, relativeTo: .caption2))
            .foregroundStyle(.black)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(.white, in: Capsule())
    }
}

// MARK: - Linha (4º em diante)

private struct LeaderboardRow: View {
    let stats: ParticipantStats

    var body: some View {
        HStack(spacing: 12) {
            Text("\(stats.rank)º")
                .font(.custom("Nunito-Bold", size: 22, relativeTo: .title3))
                .frame(width: 76)
                .frame(maxHeight: .infinity)
                .background(Color(.systemGray3), in: RoundedRectangle(cornerRadius: 24, style: .continuous))

            UserAvatarView(user: stats.user, size: 46)

            VStack(alignment: .leading, spacing: 0) {
                Text(stats.user.name)
                    .font(.custom("Nunito-Bold", size: 20, relativeTo: .title3))
                    .lineLimit(1)
                Text("\(stats.totalPages) \(stats.totalPages == 1 ? "página" : "páginas")")
                    .font(.custom("Nunito-Regular", size: 12, relativeTo: .caption))
            }

            Spacer()
        }
        .frame(height: 76)
        .background(Color(.bwCard), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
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
