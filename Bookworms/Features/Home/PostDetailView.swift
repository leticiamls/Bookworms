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
    let checkIn: CheckIn

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                photo
                texts
                pagesBadge
                BookCardView(book: checkIn.book)
            }
            .padding()
        }
        .background(.bwBackground)
        .contentMargins(.bottom, 80, for: .scrollContent)
        .navigationTitle("Publicação")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Seções

    private var header: some View {
        let author = store.author(for: checkIn)
        return HStack(spacing: 12) {
            UserAvatarView(user: author, size: 44)
            Text(author?.name ?? "Alguém")
                .font(.headline)
            Spacer()
            Text(checkIn.createdAt, format: .dateTime.day().month().hour().minute())
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var photo: some View {
        if let data = checkIn.photoData, let image = UIImage(data: data) {
            Color.clear
                .frame(height: 320)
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
            VStack(alignment: .leading, spacing: 8) {
                if let title = checkIn.postTitle {
                    Text(title)
                        .font(.title2.bold())
                }
                if let quote = checkIn.quote {
                    Text("“\(quote)”")
                        .font(.body.italic())
                }
            }
        }
    }

    private var pagesBadge: some View {
        let unit = checkIn.pagesRead == 1 ? "página lida" : "páginas lidas"
        return Label("+\(checkIn.pagesRead) \(unit) neste check-in", systemImage: "book.fill")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.bwGreen)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.bwGreen.opacity(0.15), in: Capsule())
    }
}

#Preview {
    let store = AppStore.preview
    return NavigationStack {
        PostDetailView(checkIn: store.checkIns[1])
    }
    .environment(store)
}
