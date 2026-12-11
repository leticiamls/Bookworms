//
//  BookCoverView.swift
//  Bookworms
//
import SwiftUI

struct BookCoverView: View {
    let url: URL?
    var width: CGFloat = 48

    var body: some View {
        AsyncImage(url: url) { phase in
            if let image = phase.image {
                image.resizable().scaledToFill()
            } else {
                placeholder
            }
        }
        .frame(width: width, height: width * 4 / 3)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var placeholder: some View {
        Image(systemName: "book.closed.fill")
            .font(.system(size: width * 0.4))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.bwGreen)
    }
}
