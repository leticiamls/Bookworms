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
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("SUA PRÓXIMA\nHISTÓRIA\nCOMEÇA AQUI.")
                            .font(.bwDisplay(30))
                        Text("Antes de abrir o livro, como podemos chamar você?")
                            .font(.bwBody())
                            .foregroundStyle(.secondary)
                    }

                    avatarPicker
                        .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Seu nome").font(.bwBold(15))
                        TextField("Como você quer aparecer?", text: $name)
                            .textContentType(.name)
                            .submitLabel(.done)
                            .onSubmit { if canContinue { submit() } }
                            .bwInput()
                            .bwMaxLength($name, 20)
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.bwBody(14))
                            .foregroundStyle(.red)
                    }
                }
                .padding(.top, 32)
            }
            .scrollDismissesKeyboard(.interactively)

            Button(action: submit) {
                if isSubmitting {
                    ProgressView().tint(.white)
                } else {
                    Text("Começar")
                }
            }
            .buttonStyle(.bwPrimary)
            .disabled(!canContinue)
        }
        .padding(24)
        .background(.bwBackground)
        .task(id: photoItem) {
            await loadPhoto(from: photoItem)
        }
    }

    private var avatarPicker: some View {
        PhotosPicker(selection: $photoItem, matching: .images) {
            VStack(spacing: 12) {
                Group {
                    if let avatarData, let image = UIImage(data: avatarData) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "person.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(.bwPink)
                    }
                }
                .frame(width: 96, height: 96)
                .clipShape(Circle())

                Text(avatarData == nil ? "Adicionar foto" : "Trocar foto")
                    .font(.bwBold(15))
                    .foregroundStyle(.bwGreen)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Escolher foto de perfil")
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
