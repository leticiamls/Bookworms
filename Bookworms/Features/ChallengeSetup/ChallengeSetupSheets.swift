//
//  ChallengeSetupViewa.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI
import UIKit

struct CreateChallengeSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var endDate = Calendar.current.date(byAdding: .day, value: 30, to: .now) ?? .now
    @State private var targetCheckIns = 20
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    @State private var createdChallenge: Challenge?

    private var canSubmit: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSubmitting
    }

    var body: some View {
        NavigationStack {
            if let challenge = createdChallenge {
                InviteCreatedSuccessView(challenge: challenge) {
                    Task {
                        await store.enterChallenge(challenge)
                        dismiss()
                    }
                }
                .interactiveDismissDisabled()
            } else {
                Form {
                    Section("Detalhes do Desafio") {
                        TextField("Ex: Desafio de Natal", text: $title)
                        DatePicker(
                            "Data final",
                            selection: $endDate,
                            in: Calendar.current.date(byAdding: .day, value: 1, to: .now)!...,
                            displayedComponents: .date
                        )
                        Stepper("Meta: \(targetCheckIns) check-ins", value: $targetCheckIns, in: 3...365)
                    }

                    if let errorMessage {
                        Section {
                            Text(errorMessage).foregroundStyle(.red)
                        }
                    }
                }
                .navigationTitle("Novo Desafio")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancelar") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Criar") { create() }
                            .disabled(!canSubmit)
                    }
                }
            }
        }
    }

    private func create() {
        isSubmitting = true
        errorMessage = nil
        Task {
            do {
                createdChallenge = try await store.createChallenge(
                    title: title,
                    endDate: endDate,
                    targetCheckIns: targetCheckIns
                )
            } catch {
                errorMessage = error.localizedDescription
            }
            isSubmitting = false
        }
    }
}

/// Exibido logo após criar o desafio (e reutilizável no botão "Convidar" da Home)
struct InviteCreatedSuccessView: View {
    let challenge: Challenge
    let onDone: () -> Void
    @State private var copied = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "party.popper.fill")
                .font(.system(size: 48))
                .foregroundStyle(.tint)

            VStack(spacing: 8) {
                Text("Desafio criado!")
                    .font(.title2.bold())
                Text("Compartilhe o código ou link abaixo para convidar seus amigos.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            // Box do código de 6 caracteres
            VStack(spacing: 8) {
                Text(challenge.inviteCode)
                    .font(.system(size: 32, weight: .bold, design: .monospaced))
                    .tracking(4)

                Button {
                    UIPasteboard.general.string = challenge.inviteCode
                    copied = true
                } label: {
                    Label(copied ? "Código copiado!" : "Copiar código", systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.footnote.weight(.medium))
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))

            ShareLink(item: challenge.inviteShareText) {
                Label("Compartilhar convite", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Button("Ir para o desafio", action: onDone)
                .buttonStyle(.bordered)
                .controlSize(.large)

            Spacer()
        }
        .padding(24)
    }
}

struct JoinChallengeSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var code = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Digite o código de 6 caracteres recebido no convite.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                TextField("NATAL7", text: $code)
                    .font(.system(size: 28, weight: .bold, design: .monospaced))
                    .multilineTextAlignment(.center)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .padding()
                    .background(.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                    .onChange(of: code) { _, newValue in
                        let clean = InviteHelper.normalize(newValue)
                        code = String(clean.prefix(6))
                    }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                Button {
                    join()
                } label: {
                    Text(isSubmitting ? "Entrando..." : "Entrar no Desafio")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(code.count != 6 || isSubmitting)

                Spacer()
            }
            .padding(24)
            .navigationTitle("Entrar com Código")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }

    private func join() {
        isSubmitting = true
        errorMessage = nil
        Task {
            do {
                try await store.joinChallenge(code: code)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
            isSubmitting = false
        }
    }
}
