//
//  AddCheckInViewModel.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI
import PhotosUI
import Observation
import UIKit

@MainActor
@Observable
final class AddCheckInViewModel {
    // Campos do formulário
    var selectedBook: Book?
    var pagesText = ""
    var minutesText = ""
    var postTitle = ""
    var quote = ""
    var photoItem: PhotosPickerItem?

    // Estado
    private(set) var photoData: Data?
    var isPublishing = false
    var errorMessage: String?

    /// Número de páginas válido (1 a 2000) ou nil.
    var pagesRead: Int? {
        guard let value = Int(pagesText), (1...2000).contains(value) else { return nil }
        return value
    }

    /// Mostra o aviso só depois que a pessoa digitou algo inválido.
    var showsPagesError: Bool {
        !pagesText.isEmpty && pagesRead == nil
    }
    
    /// Tempo opcional, de 1 min a 24 h.
    var readingMinutes: Int? {
        guard let value = Int(minutesText), (1...1440).contains(value) else { return nil }
        return value
    }

    var showsMinutesError: Bool {
        !minutesText.isEmpty && readingMinutes == nil
    }
    
    var hasTitle: Bool {
        !postTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var canPublish: Bool {
        selectedBook != nil
            && pagesRead != nil
            && hasTitle
            && photoData != nil
            && !isPublishing
    }

    func loadPhoto() async {
        guard let item = photoItem else { return }
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else { return }
            photoData = image.resizedJPEGData(maxDimension: 1080)
        } catch {
            errorMessage = "Não foi possível carregar a foto."
        }
    }

    func removePhoto() {
        photoItem = nil
        photoData = nil
    }
    
    func setPhoto(_ data: Data) {
        photoData = data
    }
    
    func publish(using store: AppStore) async -> Bool {
        guard let book = selectedBook, let pages = pagesRead,
              hasTitle, photoData != nil else { return false }
        isPublishing = true
        errorMessage = nil
        defer { isPublishing = false }

        do {
            _ = try await store.addCheckIn(
                book: book,
                pagesRead: pages,
                readingMinutes: readingMinutes,
                postTitle: postTitle,
                quote: quote,
                photoData: photoData
            )
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
