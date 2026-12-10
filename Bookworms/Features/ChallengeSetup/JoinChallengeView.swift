//
//  JoinChallengeView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 10/12/26.
//
import SwiftUI
import UIKit

struct JoinChallengeView: View {
    @Environment(AppStore.self) private var store
    let onCreateInstead: () -> Void

    @State private var code = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    private var hasError: Bool { errorMessage != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BWBackButton()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ENTRAR EM UM DESAFIO").bwEyebrow()
                        Text("SUA TURMA\nESPERA VOCÊ.")
                            .font(.bwDisplay(28))
                            .foregroundStyle(.bwBlue)
                        Text("Cole o código que alguém do grupo compartilhou com você.")
                            .font(.bwBody())
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Código do grupo").font(.bwBold(15))
                        codeField
                        if let errorMessage {
                            Text(errorMessage)
                                .font(.bwBold(15))
                                .foregroundStyle(.red)
                            Text("Confira se o código foi digitado corretamente ou peça um novo convite ao grupo.")
                                .font(.bwBody(13))
                                .foregroundStyle(.secondary)
                        } else {
                            Text("O código aparece no convite do seu grupo.")
                                .font(.bwBody(13))
                                .foregroundStyle(.secondary)
                        }
                    }

                    noCodeCard
                }
                .padding(.top, 16)
            }
            .scrollDismissesKeyboard(.interactively)

            Button(action: join) {
                if isSubmitting {
                    ProgressView().tint(.white)
                } else {
                    Text(hasError ? "Tentar novamente" : "Entrar no grupo")
                }
            }
            .buttonStyle(.bwPrimary)
            .disabled(code.count != 6 || isSubmitting)
        }
        .padding(24)
        .background(.bwBackground)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var codeField: some View {
        HStack {
            TextField("Ex.: BW7K2P", text: $code)
                .font(.bwBold(20))
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .onChange(of: code) { _, newValue in
                    let clean = String(InviteHelper.normalize(newValue).prefix(6))
                    if clean != code { code = clean }
                    errorMessage = nil
                }

            Button("Colar") {
                if let text = UIPasteboard.general.string { code = text }
            }
            .font(.bwBold(15))
            .foregroundStyle(.bwGreen)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(hasError ? Color.red.opacity(0.06) : Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(hasError ? Color.red : Color(.systemGray4), lineWidth: hasError ? 1.5 : 1)
        )
    }

    private var noCodeCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ainda não tem um código?").font(.bwBold(17))
            Text("Peça para quem criou o desafio ou comece um grupo com a sua turma.")
                .font(.bwBody(16))
                .foregroundStyle(.secondary)
            Button("Criar grupo", action: onCreateInstead)
                .font(.bwBold(15))
                .foregroundStyle(.bwBlue)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.top, 8)
        }
        .padding(20)
        .background(Color.bwBlue.opacity(0.08), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func join() {
        isSubmitting = true
        errorMessage = nil
        Task {
            do {
                try await store.joinChallenge(code: code)
            } catch let error as BookwormsError where error == .invalidInviteCode || error == .challengeNotFound {
                errorMessage = "Código inválido. Tente novamente."
            } catch {
                errorMessage = error.localizedDescription
            }
            isSubmitting = false
        }
    }
}

#Preview {
    NavigationStack {
        JoinChallengeView {}
    }
    .environment(AppStore.preview)
}
