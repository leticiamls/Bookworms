//
//  BookCardView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 09/12/26.
//
import SwiftUI

struct BookCardView: View {
    let book: Book

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "book.closed.fill")
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 48, height: 64)
                .background(.bwGreen, in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(book.title)
                    .font(.custom("DelaGothicOne-Regular", size: 16, relativeTo: .headline))
                if let author = book.author {
                    Text(author)
                        .font(.custom("Nunito-Regular", size: 16, relativeTo: .subheadline))
                }
            }

            Spacer()
        }
        .padding(16)
        .background(Color(.systemGray6),
                    in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

#Preview {
    BookCardView(book: Book(title: "O Cortiço", author: "Aluísio Azevedo"))
        .padding()
}
