//
//  ProfileView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//

import SwiftUI

import SwiftUI

struct ProfileView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Dias de leitura")
                            .font(.title3.bold())

                        ReadingCalendarView(readingDays: store.currentUserReadingDays)
                            .padding(8)
                            .background(.bwCard, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    booksSection
                }
                .padding()
            }
            .contentMargins(.bottom, 80, for: .scrollContent)
            .background(.bwBackground)
            .navigationTitle("Perfil")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            UserAvatarView(user: store.currentUser, size: 120)
                .overlay(Circle().stroke(.bwPink, lineWidth: 4))

            Text(store.currentUser?.name ?? "Leitor")
                .font(.title.bold())
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color.bwPink.opacity(0.15),
                    in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    @ViewBuilder
    private var booksSection: some View {
        let books = store.currentUserBooks

        VStack(alignment: .leading, spacing: 12) {
            Text("Meus livros")
                .font(.title3.bold())

            if books.isEmpty {
                Text("Os livros dos seus check-ins aparecem aqui.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(books, id: \.self) { book in
                    BookCardView(book: book)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ProfileView()
        .environment(AppStore.preview)
}
