//
//  BWStile.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 10/12/26.
//
import SwiftUI

// MARK: - Fontes

extension Font {
    static func bwDisplay(_ size: CGFloat) -> Font {
        .custom("DelaGothicOne-Regular", size: size, relativeTo: .largeTitle)
    }
    static func bwBody(_ size: CGFloat = 17) -> Font {
        .custom("Nunito-Regular", size: size, relativeTo: .body)
    }
    static func bwBold(_ size: CGFloat = 17) -> Font {
        .custom("Nunito-Bold", size: size, relativeTo: .body)
    }
}

// MARK: - Botões

struct BWPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.bwBold(16))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Color.bwGreen.opacity(isEnabled ? 1 : 0.4),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

struct BWSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.bwBold(16))
            .foregroundStyle(.bwGreen)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Color.bwGreen.opacity(0.1),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension ButtonStyle where Self == BWPrimaryButtonStyle {
    static var bwPrimary: Self { .init() }
}

extension ButtonStyle where Self == BWSecondaryButtonStyle {
    static var bwSecondary: Self { .init() }
}

// MARK: - Textos e campos

extension View {
    /// Sobretítulo verde em maiúsculas (ex.: "NOVO DESAFIO").
    func bwEyebrow() -> some View {
        self.font(.bwBold(14)).foregroundStyle(.bwGreen)
    }

    func bwInput() -> some View {
        self
            .font(.bwBody())
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color(.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color(.systemGray4))
            )
    }
    /// Corta o texto quando passa do limite.
    func bwMaxLength(_ text: Binding<String>, _ max: Int) -> some View {
        onChange(of: text.wrappedValue) { _, newValue in
            if newValue.count > max {
                text.wrappedValue = String(newValue.prefix(max))
            }
        }
    }
}
// MARK: - Voltar

struct BWBackButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button { dismiss() } label: {
            Label("Voltar", systemImage: "chevron.left")
                .font(.bwBold(15))
                .foregroundStyle(.bwGreen)
        }
    }
}
