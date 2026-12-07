//
//  UserAvatarView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//

import SwiftUI
import UIKit

struct UserAvatarView: View {
    let user: User?
    var size: CGFloat = 40

    var body: some View {
        Group {
            if let data = user?.avatarData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                Text(user?.initials ?? "BW")
                    .font(.system(size: size * 0.4, weight: .semibold))
                    .foregroundStyle(.green)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.green.opacity(0.15))
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityLabel(user?.name ?? "Usuário")
    }
}

#Preview {
    HStack(spacing: 16) {
        UserAvatarView(user: User(id: UUID(), name: "Beatriz Lima"), size: 32)
        UserAvatarView(user: User(id: UUID(), name: "Lucas Rocha"))
        UserAvatarView(user: nil, size: 64)
    }
}
