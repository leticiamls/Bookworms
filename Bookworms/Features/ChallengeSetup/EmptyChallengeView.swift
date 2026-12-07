//
//  EmptyChallengeView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI

struct EmptyChallengeView: View {
    @Environment(AppStore.self) private var store
    @State private var showCreateSheet = false
    @State private var showJoinSheet = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                ContentUnavailableView(
                    "Nenhum desafio ativo",
                    systemImage: "books.vertical.fill",
                    description: Text("Crie um desafio de leitura com amigos ou entre usando um código de 6 dígitos.")
                )

                VStack(spacing: 12) {
                    Button {
                        showCreateSheet = true
                    } label: {
                        Text("Criar Desafio")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)

                    Button {
                        showJoinSheet = true
                    } label: {
                        Text("Entrar com Código")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }
                .padding(.horizontal, 24)
            }
            .sheet(isPresented: $showCreateSheet) {
                CreateChallengeSheet()
            }
            .sheet(isPresented: $showJoinSheet) {
                JoinChallengeSheet()
            }
            .alert(
                "Convite inválido",
                isPresented: Binding(
                    get: { store.inviteErrorMessage != nil },
                    set: { if !$0 { store.inviteErrorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(store.inviteErrorMessage ?? "")
            }
        }
    }
}
