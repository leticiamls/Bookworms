//
//  BWTheme.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 11/12/26.
//
import SwiftUI

enum BWTheme: String, CaseIterable, Identifiable {
    case green, black, blue, pink, yellow

    var id: String { rawValue }

    /// Cor forte: card do desafio e barra de progresso.
    var accent: Color {
        switch self {
        case .green:  .bwGreen
        case .black:  .bwText
        case .blue:   .bwBlue
        case .pink:   .bwPink
        case .yellow: .bwYellow
        }
    }

    /// Cor clara: fundo dos cards do feed.
    var tint: Color { accent.opacity(0.18) }
    
    /// Cor do texto e dos ícones em cima do accent.
    var onAccent: Color {
        self == .black ? Color(.systemBackground) : .white
    }

    var name: String {
        switch self {
        case .green:  "Verde"
        case .black:  "Preto"
        case .blue:   "Azul"
        case .pink:   "Rosa"
        case .yellow: "Amarelo"
        }
    }

    static let storageKey = "bwTheme"
}
