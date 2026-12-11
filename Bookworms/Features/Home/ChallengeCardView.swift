//
//  ChallengeCardView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 07/12/26.
//

import SwiftUI
import UIKit

struct ChallengeCardView: View {
    let challenge: Challenge
    let totalPages: Int
    let streak: Int

    @State private var didCopy = false
    @AppStorage(BWTheme.storageKey) private var theme: BWTheme = .green

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(challenge.title.uppercased())
                .font(.system(size: 26, weight: .black).width(.expanded))
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            copyCodeButton

            Spacer(minLength: 20)

            HStack {
                stat(icon: "trophy.fill", value: totalPages)
                Spacer()
                stat(icon: "person.2.fill", value: challenge.members.count)
                Spacer()
                stat(icon: "flame.fill", value: streak)
            }
        }
        .foregroundStyle(theme.onAccent)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.accent, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .sensoryFeedback(.success, trigger: didCopy) { _, newValue in newValue }
        .task(id: didCopy) {
            guard didCopy else { return }
            try? await Task.sleep(for: .seconds(2))
            didCopy = false
        }
    }

    private func stat(icon: String, value: Int, tint: Color? = nil) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(tint ?? theme.onAccent)
            Text("\(value)")
                .contentTransition(.numericText())
        }
        .font(.headline.weight(.heavy))
    }

    private var copyCodeButton: some View {
        Button {
            UIPasteboard.general.string = challenge.inviteCode
            didCopy = true
        } label: {
            Label(didCopy ? "COPIADO" : challenge.inviteCode,
                  systemImage: didCopy ? "checkmark" : "doc.on.doc")
                .font(.caption.weight(.heavy).width(.expanded))
                .foregroundStyle(theme.accent)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(theme.onAccent, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Copiar código de convite \(challenge.inviteCode)")
    }
}

#Preview {
    ChallengeCardView(challenge: AppStore.preview.activeChallenge!, totalPages: 14, streak: 14)
        .padding()
}
