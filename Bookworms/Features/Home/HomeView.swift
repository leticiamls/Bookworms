//
//  HomeView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI

struct HomeView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let challenge = store.activeChallenge {
                        VStack(spacing: 12) {
                            ChallengeCardView(
                                challenge: challenge,
                                totalPages: store.currentUserStats?.totalPages ?? 0,
                                streak: store.currentUserStats?.currentStreak ?? 0
                            )

                            VStack(alignment: .trailing, spacing: 6) {
                                ProgressView(value: challenge.timeProgress())
                                    .tint(.bwGreen)
                                Text(challenge.daysRemainingText)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    feed
                }
                .padding()
            }
            .refreshable {
                await store.refresh()
            }
            .contentMargins(.bottom, 80, for: .scrollContent) // espaço para o botão +
            .background(.bwBackground)
            .navigationDestination(for: CheckIn.self) { checkIn in
                PostDetailView(checkIn: checkIn)
            }
        }
    }

    @ViewBuilder
    private var feed: some View {
        let sections = store.groupedFeed

        if sections.isEmpty {
            ContentUnavailableView(
                "Nenhum check-in ainda",
                systemImage: "book.closed",
                description: Text("Toque no + para registrar sua leitura de hoje e sair na frente.")
            )
            .padding(.top, 24)
        } else {
            LazyVStack(alignment: .leading, spacing: 12) {
                ForEach(sections, id: \.day) { section in
                    Text(sectionTitle(for: section.day))
                        .font(.headline)
                        .padding(.top, 8)

                    ForEach(section.items) { checkIn in
                        NavigationLink(value: checkIn) {
                            CheckInRowView(checkIn: checkIn, author: store.author(for: checkIn))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func sectionTitle(for day: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(day) { return "Hoje" }
        if calendar.isDateInYesterday(day) { return "Ontem" }
        return day.formatted(.dateTime.day().month(.wide))
    }
}

#Preview("Com check-ins") {
    HomeView()
        .environment(AppStore.preview)
}

#Preview("Feed vazio") {
    let store = AppStore.preview
    store.checkIns = []
    return HomeView()
        .environment(store)
}
