//
//  MainTabView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI

enum MainTab: Hashable {
    case home, leaderboard, profile
}

struct MainTabView: View {
    @State private var selectedTab: MainTab = .home
    @State private var isShowingNewCheckIn = false

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem { Label("Início", systemImage: "house.fill") }
                .tag(MainTab.home)

            LeaderboardView()
                .tabItem { Label("Ranking", systemImage: "trophy.fill") }
                .tag(MainTab.leaderboard)

            ProfileView()
                .tabItem { Label("Perfil", systemImage: "person.crop.circle.fill") }
                .tag(MainTab.profile)
        }
        .tint(.green)
        .overlay(alignment: .bottomTrailing) {
            NewCheckInButton { isShowingNewCheckIn = true }
                .padding(.trailing, 20)
                .padding(.bottom, 64) // fica acima da tab bar
        }
        .sheet(isPresented: $isShowingNewCheckIn) {
            Text("Novo check-in (Etapa 2)")
                .presentationDetents([.medium])
        }
    }
}

private struct NewCheckInButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(.green, in: Circle())
                .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
        }
        .accessibilityLabel("Novo check-in")
    }
}

#Preview {
    MainTabView()
        .environment(AppStore.preview)
}
