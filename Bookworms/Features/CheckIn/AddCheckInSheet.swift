import SwiftUI

struct AddCheckInSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var displayScale

    @State private var stickerImage: Image?
    @State private var viewModel = AddCheckInViewModel()
    @State private var isShowingBookPicker = false
    @State private var isShowingCamera = false
    var initialPhoto: Data? = nil
    var onPublished: () -> Void = {}

    private let labelFont = Font.custom("Nunito-Bold", size: 15, relativeTo: .subheadline)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let title = store.activeChallenge?.title {
                        Text(title.uppercased())
                            .font(.custom("DelaGothicOne-Regular", size: 22, relativeTo: .title2))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }

                    photoHeader

                    field("Título") {
                        TextField("Mais um capítulo pra conta", text: $viewModel.postTitle)
                            .bwMaxLength($viewModel.postTitle, 40)
                            .bwInput()
                    }

                    field("Descrição (opcional)") {
                        TextField("Um trecho que ficou com você…", text: $viewModel.quote, axis: .vertical)
                            .lineLimit(1...4)
                            .bwMaxLength($viewModel.quote, 280)
                            .bwInput()
                    }

                    bookField

                    field("Progresso") {
                        TextField("Quantas páginas você leu?", text: $viewModel.pagesText)
                            .keyboardType(.numberPad)
                            .bwInput()
                        if viewModel.showsPagesError {
                            Text("Digite um número entre 1 e 2000.")
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                    
                    field("Tempo de leitura (opcional)") {
                        TextField("Quantos minutos? Ex.: 45", text: $viewModel.minutesText)
                            .keyboardType(.numberPad)
                            .bwInput()
                        if viewModel.showsMinutesError {
                            Text("Digite um número entre 1 e 1440.")
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }

                    stickerSection

                    if let error = viewModel.errorMessage {
                        Text(error).foregroundStyle(.red)
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(.bwBackground)
            .navigationTitle("Novo Check-In")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(viewModel.isPublishing)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel("Cancelar")
                }
                ToolbarItem(placement: .confirmationAction) {
                    publishButton
                }
            }
            .task(id: stickerContent) {
                renderSticker(stickerContent)
            }
            .onAppear {
                if let initialPhoto, viewModel.photoData == nil {
                    viewModel.setPhoto(initialPhoto)
                }
                if viewModel.selectedBook == nil {
                    viewModel.selectedBook = store.currentUserBooks.first
                }
            }
            .sheet(isPresented: $isShowingBookPicker) {
                BookPickerSheet(selectedBook: viewModel.selectedBook) { book in
                    viewModel.selectedBook = book
                }
            }
            .fullScreenCover(isPresented: $isShowingCamera) {
                CameraView { data in
                    viewModel.setPhoto(data)
                    isShowingCamera = false
                } onCancel: {
                    isShowingCamera = false
                }
            }
        }
    }

    // MARK: - Partes

    private func field<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(labelFont)
            content()
        }
    }

    private var photoHeader: some View {
        Button {
            isShowingCamera = true
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(.bwBlue)
                if let data = viewModel.photoData, let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "camera.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.white)
                }
            }
            .frame(width: 180, height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(alignment: .bottom) {
                Image(systemName: "pencil")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(.bwGreen, in: Circle())
                    .offset(y: 14)
            }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .padding(.bottom, 14)
        .accessibilityLabel("Trocar foto")
    }

    private var bookField: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Livro").font(labelFont)
                Spacer()
                if viewModel.selectedBook != nil {
                    Button("Trocar") { isShowingBookPicker = true }
                        .font(labelFont)
                        .tint(.bwGreen)
                }
            }

            Button {
                isShowingBookPicker = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "book.closed.fill")
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 60)
                        .background(.bwGreen, in: RoundedRectangle(cornerRadius: 6))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(viewModel.selectedBook?.title ?? "Escolher livro")
                            .font(.custom("Nunito-Bold", size: 17, relativeTo: .headline))
                        if let author = viewModel.selectedBook?.author {
                            Text(author)
                                .font(labelFont)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                }
                .padding(12)
                .background(Color(.systemGray5), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .buttonStyle(.plain)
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
            if viewModel.isPublishing {
                ProgressView()
            } else {
                Image(systemName: "arrow.up")
            }
        }
        .buttonStyle(.borderedProminent)
        .tint(.bwGreen)
        .disabled(!viewModel.canPublish)
        .accessibilityLabel("Publicar check-in")
    }

    // MARK: - Sticker

    private var stickerContent: StickerContent? {
        guard let book = viewModel.selectedBook,
              let pages = viewModel.pagesRead else { return nil }
        return StickerContent(
            userName: store.currentUser?.name ?? "Leitor",
            pages: pages,
            book: book,
            minutes: viewModel.readingMinutes
        )
    }

    @ViewBuilder
    private var stickerSection: some View {
        if let content = stickerContent {
            VStack(alignment: .leading, spacing: 8) {
                Text("Seu sticker").font(labelFont)
                StickerView(content: content)
                    .scaleEffect(0.6)
                    .frame(maxWidth: .infinity)
                    .frame(height: 340)
                    .background(.bwBlue, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                if let stickerImage {
                    ShareLink(
                        item: stickerImage,
                        preview: SharePreview("Sticker BookWorms", image: stickerImage)
                    ) {
                        Label("Exportar sticker", systemImage: "square.and.arrow.up")
                    }
                    .tint(.bwGreen)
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
            content: StickerView(content: content).frame(width: 360).padding(24)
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
