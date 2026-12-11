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
    @Environment(AppStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab: MainTab = .home
    @State private var isShowingCamera = false
    @State private var capturedPhoto: CapturedPhoto?
    @State private var newCheckInPhoto: CapturedPhoto?

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(MainTab.home)
                    .toolbar(.hidden, for: .tabBar)

                LeaderboardView()
                    .tag(MainTab.leaderboard)
                    .toolbar(.hidden, for: .tabBar)

                ProfileView()
                    .tag(MainTab.profile)
                    .toolbar(.hidden, for: .tabBar)
            }

            if !store.isViewingPost {
                BWTabBar(selection: $selectedTab)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if !store.isViewingPost && !store.isChallengeFinished {
                NewCheckInButton { isShowingCamera = true }
                    .padding(.trailing, 20)
                    .padding(.bottom, 84)
            }
        }
        .fullScreenCover(isPresented: $isShowingCamera, onDismiss: {
            newCheckInPhoto = capturedPhoto
            capturedPhoto = nil
        }) {
            CameraView { data in
                capturedPhoto = CapturedPhoto(data: data)
                isShowingCamera = false
            } onCancel: {
                isShowingCamera = false
            }
        }
        .sheet(item: $newCheckInPhoto) { photo in
            AddCheckInSheet(initialPhoto: photo.data) { selectedTab = .home }
        }
        .task { await ReminderService.scheduleDailyReminder() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await store.refresh() }
            }
        }
    }
}

// MARK: - Tab bar

private struct BWTabBar: View {
    @Binding var selection: MainTab

    var body: some View {
        HStack {
            item(.home, icon: "book.fill", color: .bwPink, label: "Check-ins")
            item(.leaderboard, icon: "trophy.fill", color: .bwYellow, label: "Ranking")
            item(.profile, icon: "person.fill", color: .bwBlue, label: "Perfil")
        }
        .padding(.horizontal, 32)
        .padding(.top, 10)
        .padding(.bottom, 4)
        .background(Color(.bwBackground).ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Divider() }
        .animation(.snappy, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func item(_ tab: MainTab, icon: String, color: Color, label: String) -> some View {
        let isSelected = selection == tab

        return Button {
            selection = tab
        } label: {
            Image(systemName: icon)
                .font(.system(size: 26))
                .foregroundStyle(color)
                .frame(width: 54, height: 54)
                .overlay {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(color, lineWidth: 2.5)
                    }
                }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Botão +

private struct NewCheckInButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(.bwGreen, in: Circle())
                .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
        }
        .accessibilityLabel("Novo check-in")
    }
}

struct CapturedPhoto: Identifiable {
    let id = UUID()
    let data: Data
}

#Preview {
    MainTabView()
        .environment(AppStore.preview)
}
