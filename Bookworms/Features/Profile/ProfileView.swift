import SwiftUI

struct ProfileView: View {
    @AppStorage(BWTheme.storageKey) private var theme: BWTheme = .green
    @Environment(AppStore.self) private var store
    /// nil = meu perfil. Com valor = perfil de outro membro.
    var user: User? = nil
    
    private var shown: User? { user ?? store.currentUser }
    private var isMe: Bool { user == nil || user?.id == store.currentUser?.id }
    @State private var isEditing = false
    @State private var isConfirmingLeave = false
    @State private var leaveError: String?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Color.bwPink
                    .frame(height: 90)
                    .overlay(alignment: .topTrailing) {
                        if isMe {
                            Button { isEditing = true } label: {
                                Image(systemName: "pencil")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 44, height: 44)
                                    .background(.white.opacity(0.25), in: Circle())
                            }
                            .padding(.trailing, 20)
                            .accessibilityLabel("Editar perfil")
                        }
                    }
                
                VStack(spacing: 20) {
                    UserAvatarView(user: shown, size: 140)
                        .padding(.top, -70)
                    
                    Text((shown?.name ?? "Leitor").uppercased())
                        .font(.custom("DelaGothicOne-Regular", size: 28, relativeTo: .title))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 20)
                    
                    statsRow
                    
                    Text(isMe ? "SEUS STREAKS" : "STREAKS")
                        .font(.custom("DelaGothicOne-Regular", size: 18, relativeTo: .headline))
                        .padding(.top, 8)
                    
                    ReadingCalendarView(readingDays: shown.map { store.readingDays(for: $0.id) } ?? [])
                    
                    if isMe {
                        Text("TEMA")
                            .font(.custom("DelaGothicOne-Regular", size: 18, relativeTo: .headline))
                            .padding(.top, 8)

                        HStack(spacing: 16) {
                            ForEach(BWTheme.allCases) { option in
                                Button { theme = option } label: {
                                    Circle()
                                        .fill(option.accent)
                                        .frame(width: 44, height: 44)
                                        .overlay {
                                            if theme == option {
                                                Image(systemName: "checkmark")
                                                    .font(.headline.weight(.bold))
                                                    .foregroundStyle(option.onAccent)
                                            }
                                        }
                                        .padding(3)
                                        .overlay(Circle().stroke(theme == option ? option.accent : .clear, lineWidth: 2))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Tema \(option.name)")
                                .accessibilityAddTraits(theme == option ? .isSelected : [])
                            }
                        }
                        .sensoryFeedback(.selection, trigger: theme)
                        
                        Button("Sair do grupo", role: .destructive) { isConfirmingLeave = true }
                            .font(.bwBold(16))
                            .padding(.top, 16)
                    }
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
        .sheet(isPresented: $isEditing) {
            EditProfileView()
        }
        .confirmationDialog("Sair do grupo?", isPresented: $isConfirmingLeave, titleVisibility: .visible) {
            Button("Sair", role: .destructive) {
                Task {
                    do { try await store.leaveChallenge() }
                    catch { leaveError = error.localizedDescription }
                }
            }
        } message: {
            Text("Você sai do ranking. Para voltar, vai precisar do código de convite.")
        }
        .alert("Não foi possível sair", isPresented: Binding(
            get: { leaveError != nil },
            set: { if !$0 { leaveError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(leaveError ?? "")
        }
    }
    
    // MARK: - Números
    
    private var statsRow: some View {
        let stats = shown.flatMap { store.stats(for: $0.id) }
        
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
