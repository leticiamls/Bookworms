//
//  CheckInRowView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 07/12/26.
//
import SwiftUI
import UIKit

struct CheckInRowView: View {
    let checkIn: CheckIn
    let author: User?
    @AppStorage(BWTheme.storageKey) private var theme: BWTheme = .green
    
    var body: some View {
        HStack(spacing: 12) {
            thumbnail
            
            VStack(alignment: .leading, spacing: 2) {
                Text(author?.name ?? "Alguém")
                    .font(.headline)
                Text(snippet)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            
            Spacer(minLength: 8)
            
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.tint, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    /// Por enquanto: citação ou livro. No passo 1.5 o título do post entra primeiro.
    private var snippet: String {
        if let title = checkIn.postTitle { return title }
        if let quote = checkIn.quote { return "“\(quote)”" }
        return checkIn.bookTitle
    }
    
    /// Foto do check-in, se houver. Se não, o avatar de quem postou.
    @ViewBuilder
    private var thumbnail: some View {
        if let data = checkIn.photoData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        } else {
            UserAvatarView(user: author, size: 56)
        }
    }
}

#Preview {
    let store = AppStore.preview
    let checkIn = store.checkIns[1]
    return CheckInRowView(checkIn: checkIn, author: store.author(for: checkIn))
        .padding()
}
