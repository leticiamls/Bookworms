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
                        ChallengeCardView(
                            challenge: challenge,
                            totalPages: store.currentUserStats?.totalPages ?? 0
                        )
                    }

                    Text("\(store.checkIns.count) check-ins no feed")
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle("Início")
        }
    }
}

#Preview {
    HomeView()
        .environment(AppStore.preview)
}
