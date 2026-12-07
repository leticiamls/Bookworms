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

    @State private var didCopy = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("DESAFIO ATIVO")
                        .font(.caption.weight(.semibold))
                        .opacity(0.8)
                    Text(challenge.title)
                        .font(.title2.bold())
                        .lineLimit(2)
                }
                Spacer()
                copyCodeButton
            }

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(totalPages)")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                Text(totalPages == 1 ? "página lida" : "páginas lidas")
                    .font(.headline)
                    .opacity(0.9)
            }

            VStack(alignment: .leading, spacing: 6) {
                ProgressView(value: challenge.timeProgress())
                    .tint(.white)
                Text(daysRemainingText)
                    .font(.footnote.weight(.medium))
                    .opacity(0.9)
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [.green, .green.opacity(0.75)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .sensoryFeedback(.success, trigger: didCopy) { _, newValue in newValue }
        .task(id: didCopy) {
            guard didCopy else { return }
            try? await Task.sleep(for: .seconds(2))
            didCopy = false
        }
    }

    private var copyCodeButton: some View {
        Button {
            UIPasteboard.general.string = challenge.inviteCode
            didCopy = true
        } label: {
            Label(didCopy ? "Copiado" : challenge.inviteCode,
                  systemImage: didCopy ? "checkmark" : "doc.on.doc")
                .font(.footnote.weight(.semibold).monospaced())
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.white.opacity(0.2), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Copiar código de convite \(challenge.inviteCode)")
    }

    private var daysRemainingText: String {
        switch challenge.daysRemaining() {
        case 0: "Último dia!"
        case 1: "Falta 1 dia"
        case let days: "Faltam \(days) dias"
        }
    }
}

#Preview {
    ChallengeCardView(challenge: AppStore.preview.activeChallenge!, totalPages: 128)
        .padding()
}
