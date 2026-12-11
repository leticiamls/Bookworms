//
//  EditProfileView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 11/12/26.
//
import SwiftUI
import PhotosUI
import UIKit

struct EditProfileView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var avatarData: Data?
    @State private var photoItem: PhotosPickerItem?
    @State private var isSaving = false
    @State private var errorMessage: String?

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSave: Bool {
        trimmedName.count >= 2 && !isSaving
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    avatarPicker
                        .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Seu nome").font(.bwBold(15))
                        TextField("Como você quer aparecer?", text: $name)
                            .textContentType(.name)
                            .bwInput()
                            .bwMaxLength($name, 20)
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.bwBody(14))
                            .foregroundStyle(.red)
                    }
                }
                .padding(24)
            }
            .background(.bwBackground)
            .navigationTitle("Editar perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        ProgressView()
                    } else {
                        Button("Salvar", action: save)
                            .disabled(!canSave)
                    }
                }
            }
            .task(id: photoItem) { await loadPhoto() }
            .onAppear {
                name = store.currentUser?.name ?? ""
                avatarData = store.currentUser?.avatarData
            }
        }
    }

    private var avatarPicker: some View {
        VStack(spacing: 12) {
            PhotosPicker(selection: $photoItem, matching: .images) {
                VStack(spacing: 12) {
                    UserAvatarView(
                        user: User(id: UUID(), name: trimmedName, avatarData: avatarData),
                        size: 120
                    )
                    Text("Trocar foto")
                        .font(.bwBold(15))
                        .foregroundStyle(.bwGreen)
                }
            }
            .buttonStyle(.plain)

            if avatarData != nil {
                Button("Remover foto", role: .destructive) {
                    avatarData = nil
                    photoItem = nil
                }
                .font(.bwBold(15))
            }
        }
    }

    private func loadPhoto() async {
        guard let photoItem else { return }
        do {
            guard let data = try await photoItem.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else { return }
            avatarData = image.resizedJPEGData(maxDimension: 512)
        } catch {
            errorMessage = "Não foi possível carregar a foto."
        }
    }

    private func save() {
        isSaving = true
        errorMessage = nil
        Task {
            do {
                try await store.updateProfile(name: trimmedName, avatarData: avatarData)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                isSaving = false
            }
        }
    }
}

#Preview {
    EditProfileView()
        .environment(AppStore.preview)
}
