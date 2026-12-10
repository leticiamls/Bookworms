//
//  BookPickerSheet.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 08/12/26.
//
import SwiftUI

struct BookPickerSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let selectedBook: Book?
    let onSelect: (Book) -> Void

    @State private var newTitle = ""
    @State private var newAuthor = ""
    @State private var newTotalPages = ""
    @FocusState private var focusedField: Field?

    private enum Field { case title, author, pages }

    private var canAdd: Bool {
        !newTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                if !store.currentUserBooks.isEmpty {
                    Section("Seus livros") {
                        ForEach(store.currentUserBooks, id: \.self) { book in
                            Button {
                                choose(book)
                            } label: {
                                bookRow(book)
                            }
                        }
                    }
                }

                Section {
                    TextField("Título", text: $newTitle)
                        .focused($focusedField, equals: .title)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .author }

                    TextField("Autor · opcional", text: $newAuthor)
                        .focused($focusedField, equals: .author)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .pages }
                    
                    TextField("Total de páginas · opcional", text: $newTotalPages)
                        .keyboardType(.numberPad)
                        .focused($focusedField, equals: .pages)

                    Button("Adicionar e usar", action: addNewBook)
                        .disabled(!canAdd)
                } header: {
                    Text("Novo livro")
                } footer: {
                    Text("Digite o título como está na capa.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(.bwBackground)
            .navigationTitle("Escolher livro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func bookRow(_ book: Book) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(book.title)
                    .foregroundStyle(.primary)
                if let author = book.author {
                    Text(author)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if book == selectedBook {
                Image(systemName: "checkmark")
                    .fontWeight(.semibold)
                    .foregroundStyle(.bwGreen)
            }
        }
    }

    private func addNewBook() {
        let title = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        // Se já existe um livro com esse título, reaproveita (evita "Torto arado" e "Torto Arado")
        if let existing = store.currentUserBooks.first(where: {
            $0.title.localizedCaseInsensitiveCompare(title) == .orderedSame
        }) {
            choose(existing)
            return
        }

        let total = Int(newTotalPages).flatMap { (1...5000).contains($0) ? $0 : nil }
        choose(Book(title: title, author: Optional(newAuthor).nilIfBlank, totalPages: total))
    }

    private func choose(_ book: Book) {
        onSelect(book)
        dismiss()
    }
}

#Preview {
    BookPickerSheet(selectedBook: Book(title: "Torto Arado", author: nil)) { book in
        print("Escolhido:", book.title)
    }
    .environment(AppStore.preview)
}
