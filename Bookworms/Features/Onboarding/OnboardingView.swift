//
//  OnboardingView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI
import PhotosUI
import UIKit

struct OnboardingView: View {
    @Environment(AppStore.self) private var store

    @State private var name = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var avatarData: Data?
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canContinue: Bool {
        trimmedName.count >= 2 && !isSubmitting
    }

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 8) {
                Text("Boas-vindas ao BookWorms")
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                Text("Como seus amigos vão te ver no desafio?")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            PhotosPicker(selection: $photoItem, matching: .images) {
                UserAvatarView(
                    user: User(id: UUID(), name: trimmedName, avatarData: avatarData),
                    size: 120
                )
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "camera.fill")
                        .font(.callout)
                        .foregroundStyle(.white)
                        .padding(10)
                        .background(.bwGreen, in: Circle())
                        .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 3))
                }
            }
            .accessibilityLabel("Escolher foto de perfil")

            TextField("Seu nome", text: $name)
                .textContentType(.name)
                .submitLabel(.done)
                .onSubmit { if canContinue { submit() } }
                .padding()
                .background(.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            Spacer()

            Button(action: submit) {
                Group {
                    if isSubmitting {
                        ProgressView()
                    } else {
                        Text("Começar")
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!canContinue)
        }
        .padding(24)
        .background(.bwBackground)
        .task(id: photoItem) {
            await loadPhoto(from: photoItem)
        }
    }

    private func loadPhoto(from item: PhotosPickerItem?) async {
        guard let item else { return }
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else { return }
            avatarData = image.resizedJPEGData(maxDimension: 512)
        } catch {
            errorMessage = "Não foi possível carregar a foto."
        }
    }

    private func submit() {
        isSubmitting = true
        errorMessage = nil
        Task {
            do {
                try await store.completeOnboarding(name: trimmedName, avatarData: avatarData)
                // Sucesso: o store muda a rota e esta tela some sozinha.
            } catch {
                errorMessage = error.localizedDescription
                isSubmitting = false
            }
        }
    }
}

#Preview {
    OnboardingView()
        .environment(AppStore(service: MockBookwormsService(seeded: false, persistent: false)))
}
