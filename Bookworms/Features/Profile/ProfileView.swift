import SwiftUI

struct ProfileView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Color.bwPink
                    .frame(height: 90)

                VStack(spacing: 20) {
                    UserAvatarView(user: store.currentUser, size: 140)
                        .padding(.top, -70)

                    Text((store.currentUser?.name ?? "Leitor").uppercased())
                        .font(.custom("DelaGothicOne-Regular", size: 28, relativeTo: .title))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 20)

                    statsRow

                    Text("SEUS STREAKS")
                        .font(.custom("DelaGothicOne-Regular", size: 18, relativeTo: .headline))
                        .padding(.top, 8)

                    ReadingCalendarView(readingDays: store.currentUserReadingDays)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 20)
                .frame(maxWidth: .infinity)
                .background(
                    Color(.bwBackground),
                    in: UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
                )
            }
        }
        .contentMargins(.bottom, 80, for: .scrollContent)
        .background {
            VStack(spacing: 0) {
                Color.bwPink
                Color(.bwBackground)
            }
            .ignoresSafeArea()
        }
    }

    // MARK: - Números

    private var statsRow: some View {
        let stats = store.currentUserStats

        return HStack(alignment: .top) {
            statItem(icon: "flame.fill",
                     value: "\(stats?.totalCheckIns ?? 0)",
                     label: "Check-Ins")
            statItem(icon: "trophy.fill",
                     value: stats.map { "\($0.rank)º" } ?? "—",
                     label: "Ranking")
            statItem(icon: "book.fill",
                     value: "\(stats?.totalPages ?? 0)",
                     label: "Páginas\nLidas")
        }
        .padding(.horizontal, 8)
    }

    private func statItem(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 2) {
                Image(systemName: icon)
                Text(value)
            }
            .font(.custom("Nunito-Black", size: 20, relativeTo: .title3))

            Text(label)
                .font(.custom("Nunito-Bold", size: 14, relativeTo: .subheadline))
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(.bwYellow)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ProfileView()
        .environment(AppStore.preview)
}
