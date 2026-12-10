//
//  ChallengeSetupViewa.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI
import UIKit

/// Exibido logo após criar o desafio.
struct InviteCreatedSuccessView: View {
    let challenge: Challenge
    let onDone: () -> Void
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label("Grupo criado!", systemImage: "checkmark")
                .font(.bwBold(15))
                .foregroundStyle(.bwGreen)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("O PRIMEIRO\nCAPÍTULO É SEU.")
                            .font(.bwDisplay(28))
                            .foregroundStyle(.bwText)
                        Text("Agora é só chamar quem vai ler junto.")
                            .font(.bwBody())
                            .foregroundStyle(.secondary)
                    }

                    challengeCard
                    codeCard

                    Text("Compartilhe o código com sua turma para entrar neste desafio.")
                        .font(.bwBody())
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 16)
            }

            VStack(spacing: 12) {
                ShareLink(item: challenge.inviteShareText) {
                    Text("Compartilhar convite")
                }
                .buttonStyle(.bwPrimary)

                Button("Ir para o grupo", action: onDone)
                    .buttonStyle(.bwSecondary)
            }
        }
        .padding(24)
        .background(.bwBackground)
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.success, trigger: copied) { _, newValue in newValue }
        .task(id: copied) {
            guard copied else { return }
            try? await Task.sleep(for: .seconds(2))
            copied = false
        }
    }

    private var challengeCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(challenge.title.uppercased())
                .font(.bwDisplay(20))
                .foregroundStyle(.white)
            Text("\(challenge.daysRemaining()) dias · até \(challenge.endDate.formatted(.dateTime.day().month(.abbreviated).year()))")
                .font(.bwBold(14))
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.bwPink, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var codeCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("CÓDIGO DE CONVITE")
                .font(.bwBold(14))
            Text(challenge.inviteCode)
                .font(.bwDisplay(32))
                .tracking(2)

            Button {
                UIPasteboard.general.string = challenge.inviteCode
                copied = true
            } label: {
                Label(copied ? "Código copiado!" : "Copiar código",
                      systemImage: copied ? "checkmark" : "doc.on.doc")
                    .font(.bwBold(15))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(.black)
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.bwYellow.opacity(0.25), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

#Preview("Convite") {
    NavigationStack {
        InviteCreatedSuccessView(challenge: AppStore.preview.activeChallenge!) {}
    }
}

