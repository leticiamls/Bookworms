//
//  AddCheckInSheet.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI
import PhotosUI

struct AddCheckInSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var displayScale
    
    @State private var stickerImage: Image?
    @State private var viewModel = AddCheckInViewModel()
    @State private var isShowingBookPicker = false
    var onPublished: () -> Void = {}

    var body: some View {
        NavigationStack {
            Form {
                bookSection
                pagesSection
                photoSection

                Section("Título · opcional") {
                    TextField("Mais um capítulo pra conta", text: $viewModel.postTitle)
                }

                Section("Citação · opcional") {
                    TextField("Um trecho que ficou com você…",
                              text: $viewModel.quote, axis: .vertical)
                        .lineLimit(2...5)
                }
                
                stickerSection

                if let error = viewModel.errorMessage {
                    Section {
                        Text(error).foregroundStyle(.red)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(.bwBackground)
            .navigationTitle("Novo check-in")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(viewModel.isPublishing)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                publishButton
            }
            .task(id: viewModel.photoItem) {
                await viewModel.loadPhoto()
            }
            .task(id: stickerContent) {
                renderSticker(stickerContent)
            }
            .onAppear {
                if viewModel.selectedBook == nil {
                    viewModel.selectedBook = store.currentUserBooks.first
                }
            }
            .sheet(isPresented: $isShowingBookPicker) {
                BookPickerSheet(selectedBook: viewModel.selectedBook) { book in
                    viewModel.selectedBook = book
                }
            }
        }
    }

    // MARK: - Seções
    
    private var bookSection: some View {
        Section {
            if let book = viewModel.selectedBook {
                HStack(spacing: 12) {
                    Image(systemName: "book.closed.fill")
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 48)
                        .background(.bwGreen, in: RoundedRectangle(cornerRadius: 6))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(book.title).font(.headline)
                        if let author = book.author {
                            Text(author).font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Button("Trocar") { isShowingBookPicker = true }
                }
            } else {
                Button {
                    isShowingBookPicker = true
                } label: {
                    Label("Escolher livro", systemImage: "plus.circle.fill")
                }
            }
        } header: {
            Text("Livro")
        }
    }

    private var pagesSection: some View {
        Section {
            TextField("Ex.: 24", text: $viewModel.pagesText)
                .keyboardType(.numberPad)
        } header: {
            Text("Páginas lidas hoje")
        } footer: {
            if viewModel.showsPagesError {
                Text("Digite um número entre 1 e 2000.")
                    .foregroundStyle(.red)
            }
        }
    }

    private var photoSection: some View {
        Section("Foto") {
            if let data = viewModel.photoData, let image = UIImage(data: data) {
                Color.clear
                    .frame(height: 180)
                    .overlay {
                        Image(uiImage: image).resizable().scaledToFill()
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .listRowInsets(EdgeInsets())

                Button("Remover foto", role: .destructive) {
                    viewModel.removePhoto()
                }
            } else {
                PhotosPicker(selection: $viewModel.photoItem, matching: .images) {
                    Label("Adicionar foto", systemImage: "photo")
                }
            }
        }
    }

    private var publishButton: some View {
        Button {
            Task {
                if await viewModel.publish(using: store) {
                    onPublished()
                    dismiss()
                }
            }
        } label: {
            Group {
                if viewModel.isPublishing {
                    ProgressView()
                } else {
                    Text("Publicar check-in")
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .disabled(!viewModel.canPublish)
        .padding()
        .background(.bwBackground)
    }
    
    // MARK: - Sticker

    private var stickerContent: StickerContent? {
        guard let book = viewModel.selectedBook,
              let pages = viewModel.pagesRead else { return nil }
        return StickerContent(
            userName: store.currentUser?.name ?? "Leitor",
            pages: pages,
            book: book
        )
    }

    @ViewBuilder
    private var stickerSection: some View {
        if let content = stickerContent {
            Section("Seu sticker") {
                StickerView(content: content)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)

                if let stickerImage {
                    ShareLink(
                        item: stickerImage,
                        preview: SharePreview("Sticker BookWorms", image: stickerImage)
                    ) {
                        Label("Exportar sticker", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    private func renderSticker(_ content: StickerContent?) {
        guard let content else {
            stickerImage = nil
            return
        }
        let renderer = ImageRenderer(
            content: StickerView(content: content).frame(width: 340)
        )
        renderer.scale = displayScale
        if let uiImage = renderer.uiImage {
            stickerImage = Image(uiImage: uiImage)
        }
    }
}

#Preview {
    AddCheckInSheet()
        .environment(AppStore.preview)
}
