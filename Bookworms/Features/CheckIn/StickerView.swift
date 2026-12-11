//
//  StickerView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI

struct StickerContent: Hashable {
    let userName: String
    let pages: Int
    let book: Book
    var minutes: Int? = nil
}

struct StickerView: View {
    let content: StickerContent
    private let cream = Color(red: 0.98, green: 0.97, blue: 0.95)

    var body: some View {
        VStack(spacing: 28) {
            stat("Páginas Lidas", "\(content.pages) \(content.pages == 1 ? "página" : "páginas")")

            if let minutes = content.minutes, minutes > 0 {
                stat("Pace", "\(pace(minutes)) pag/h")
                stat("Tempo", timeText(minutes))
            }

            Image("bwWorm")
                .resizable()
                .scaledToFit()
                .frame(width: 200)
                .padding(.vertical, 20)

            Text("BOOKWORMS")
                .font(.bwDisplay(52))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .foregroundStyle(cream)
        .multilineTextAlignment(.center)
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            Text(label).font(.bwBody(32))
            Text(value)
                .font(.bwDisplay(40))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }

    private func pace(_ minutes: Int) -> Int {
        Int((Double(content.pages) / Double(minutes) * 60).rounded())
    }

    private func timeText(_ minutes: Int) -> String {
        let h = minutes / 60, m = minutes % 60
        if h == 0 { return "\(m)min" }
        return m == 0 ? "\(h)h" : "\(h)h \(m)min"
    }
}

#Preview {
    StickerView(content: StickerContent(
        userName: "Letícia",
        pages: 123,
        book: Book(title: "O Cortiço", author: "Aluísio Azevedo"),
        minutes: 116
    ))
    .padding()
    .background(.bwBlue)
}
