//
//  PostDetailView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 07/12/26.
//
import SwiftUI
import UIKit

struct PostDetailView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let checkIn: CheckIn

    @State private var comments: [Comment] = []
    @State private var newComment = ""
    @State private var isSending = false
    @State private var commentError: String?
    @State private var isConfirmingDelete = false
    @State private var deleteError: String?
    @State private var shownProfile: User?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                photo
                texts
                progressSection
                BookCardView(book: checkIn.book)
                    .padding(.top, 8)
                commentsSection
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color(.bwBackground))
        .safeAreaInset(edge: .bottom) { commentBar }
        .toolbar(.hidden, for: .tabBar)
        .toolbar(.hidden, for: .navigationBar)
        .safeAreaInset(edge: .top) { topBar }
        .task {
            comments = (try? await store.fetchComments(for: checkIn)) ?? []
        }
        .onAppear { store.isViewingPost = true }
        .onDisappear { store.isViewingPost = false }
        .confirmationDialog("Apagar este check-in?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("Apagar", role: .destructive, action: delete)
        } message: {
            Text("As páginas saem do ranking. Isso não pode ser desfeito.")
        }
        .alert("Não foi possível apagar", isPresented: Binding(
            get: { deleteError != nil },
            set: { if !$0 { deleteError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(deleteError ?? "")
        }
        .sheet(item: $shownProfile) { user in
            ProfileView(user: user)
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Post
    private var topBar: some View {
        HStack(spacing: 12) {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.bwGreen, in: Circle())
            }
            .accessibilityLabel("Voltar")

            Text("Publicação")
                .font(.custom("Nunito-Bold", size: 22, relativeTo: .title2))

            Spacer()

            if checkIn.userID == store.currentUser?.id {
                Button { isConfirmingDelete = true } label: {
                    Image(systemName: "trash")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.red)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Apagar check-in")
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Color(.bwBackground))
    }
    
    private var header: some View {
        let author = store.author(for: checkIn)
        return VStack(alignment: .trailing, spacing: 0) {
            HStack(spacing: 12) {
                UserAvatarView(user: author, size: 46)
                Text(author?.name ?? "Alguém")
                    .font(.custom("Nunito-Bold", size: 22, relativeTo: .title2))
                    .lineLimit(1)
                Spacer()
            }
            .contentShape(Rectangle())
            .onTapGesture { shownProfile = author }
            Text(timeText(for: checkIn.createdAt))
                .font(.custom("Nunito-Regular", size: 13, relativeTo: .caption))
                .foregroundStyle(.secondary)
        }
    }

    private func timeText(for date: Date) -> String {
        if Calendar.current.isDateInToday(date) {
            date.formatted(.dateTime.hour().minute())
        } else {
            date.formatted(.dateTime.day().month(.abbreviated).hour().minute())
        }
    }

    @ViewBuilder
    private var photo: some View {
        if let data = checkIn.photoData, let image = UIImage(data: data) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
    }

    @ViewBuilder
    private var texts: some View {
        if checkIn.postTitle != nil || checkIn.quote != nil {
            VStack(alignment: .leading, spacing: 4) {
                if let title = checkIn.postTitle {
                    Text(title)
                        .font(.custom("Nunito-Bold", size: 22, relativeTo: .title2))
                }
                if let quote = checkIn.quote {
                    Text("“\(quote)”")
                        .font(.custom("Nunito-Regular", size: 16, relativeTo: .body))
                }
            }
        }
    }

    @ViewBuilder
    private var progressSection: some View {
        if let progress = store.bookProgress(at: checkIn) {
            let fraction = Double(progress.read) / Double(progress.total)
            VStack(spacing: 6) {
                Capsule()
                    .fill(Color(.systemGray5))
                    .frame(height: 6)
                    .overlay(alignment: .leading) {
                        GeometryReader { geo in
                            Capsule()
                                .fill(.bwGreen)
                                .frame(width: geo.size.width * fraction)
                        }
                    }
                HStack {
                    Text(fraction, format: .percent.precision(.fractionLength(0)))
                    Spacer()
                    Text("\(progress.read) de \(progress.total)")
                }
                .font(.custom("Nunito-Regular", size: 13, relativeTo: .caption))
                .foregroundStyle(.secondary)
            }
        } else {
            pagesBadge
        }
    }

    private var pagesBadge: some View {
        let unit = checkIn.pagesRead == 1 ? "página lida" : "páginas lidas"
        return Label("+\(checkIn.pagesRead) \(unit) neste check-in", systemImage: "book.fill")
            .font(.custom("Nunito-Bold", size: 14, relativeTo: .subheadline))
            .foregroundStyle(.bwGreen)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.bwGreen.opacity(0.15), in: Capsule())
    }

    // MARK: - Comentários

    private var commentsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Divider()
                .padding(.horizontal, -20)

            Text("Comentários")
                .font(.custom("Nunito-Regular", size: 22, relativeTo: .title2))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)

            if comments.isEmpty {
                Text("Seja a primeira pessoa a comentar.")
                    .font(.custom("Nunito-Regular", size: 15, relativeTo: .body))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            } else {
                ForEach(comments) { comment in
                    commentRow(comment)
                }
            }
        }
        .padding(.top, 8)
    }

    private func commentRow(_ comment: Comment) -> some View {
        let author = store.member(id: comment.userID)
        return HStack(alignment: .top, spacing: 10) {
            UserAvatarView(user: author, size: 32)
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(author?.name ?? "Alguém")
                        .font(.custom("Nunito-Bold", size: 15, relativeTo: .subheadline))
                    Text(timeText(for: comment.createdAt))
                        .font(.custom("Nunito-Regular", size: 12, relativeTo: .caption))
                        .foregroundStyle(.secondary)
                }
                Text(comment.text)
                    .font(.custom("Nunito-Regular", size: 15, relativeTo: .body))
            }
        }
    }

    private var canSend: Bool {
        !newComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSending
    }

    private var commentBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let commentError {
                Text(commentError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            HStack(spacing: 12) {
                TextField("Faça um comentário…", text: $newComment, axis: .vertical)
                    .lineLimit(1...4)
                    .bwMaxLength($newComment, 300)
                    .font(.custom("Nunito-Regular", size: 16, relativeTo: .body))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Color(.systemGray4))
                    )

                Button(action: send) {
                    Image(systemName: "paperplane.fill")
                        .font(.title3)
                        .foregroundStyle(canSend ? Color.white : Color(.secondaryLabel))
                        .frame(width: 44, height: 44)
                        .background(canSend ? Color.bwGreen : Color(.systemGray5), in: Circle())
                }
                .disabled(!canSend)
                .accessibilityLabel("Enviar comentário")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func send() {
        let text = newComment
        isSending = true
        commentError = nil
        Task {
            do {
                let saved = try await store.addComment(text, to: checkIn)
                comments.append(saved)
                newComment = ""
            } catch {
                commentError = error.localizedDescription
            }
            isSending = false
        }
    }
    
    private func delete() {
        Task {
            do {
                try await store.deleteCheckIn(checkIn)
                dismiss()
            } catch {
                deleteError = error.localizedDescription
            }
        }
    }
}

#Preview {
    let store = AppStore.preview
    return NavigationStack {
        PostDetailView(checkIn: store.checkIns[1])
    }
    .environment(store)
}
