//
//  StickerView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI

/// Os dados que aparecem no sticker. Hashable para sabermos quando renderizar de novo.
struct StickerContent: Hashable {
    let userName: String
    let pages: Int
    let book: Book
}

struct StickerView: View {
    let content: StickerContent

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "book.closed.fill")
                .font(.title)
                .foregroundStyle(.bwBlue)
                .frame(width: 56, height: 76)
                .background(.bwYellow, in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text("BOOKWORMS / \(content.userName.uppercased())")
                    .font(.caption.weight(.semibold))
                    .opacity(0.85)
                    .lineLimit(1)

                Text("\(content.pages) \(content.pages == 1 ? "PÁGINA" : "PÁGINAS")")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text(bookLine)
                    .font(.footnote)
                    .opacity(0.9)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(.bwBlue, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var bookLine: String {
        if let author = content.book.author {
            return "\(content.book.title) · \(author)"
        }
        return content.book.title
    }
}

#Preview {
    StickerView(content: StickerContent(
        userName: "Letícia Marreiro",
        pages: 24,
        book: Book(title: "O Cortiço", author: "Aluísio Azevedo")
    ))
    .padding()
}
