//
//  String+Helpers.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 08/12/26.
//
import Foundation

extension Optional where Wrapped == String {
    var nilIfBlank: String? {
        guard let trimmed = self?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else { return nil }
        return trimmed
    }
}
