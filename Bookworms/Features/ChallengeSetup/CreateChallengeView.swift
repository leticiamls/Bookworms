//
//  CreateChallengeView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 10/12/26.
//

import SwiftUI

struct CreateChallengeView: View {
    @Environment(AppStore.self) private var store
    let onCreated: (Challenge) -> Void

    @State private var title = ""
    @State private var endDate = Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    private let maxTitleLength = 30
    private let durations = [7, 14, 30]

    private var minEndDate: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now
    }

    private var canSubmit: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSubmitting
    }

    /// Qual chip fica amarelo: só se a data bater exatamente com 7, 14 ou 30 dias.
    private var selectedDuration: Int? {
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: .now),
                                      to: cal.startOfDay(for: endDate)).day
        return durations.first { $0 == days }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BWBackButton()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("CRIE SEU GRUPO.")
                            .font(.bwDisplay(28))
                            .foregroundStyle(.bwText)
                        Text("Junte sua turma em torno da próxima leitura.")
                            .font(.bwBody())
                            .foregroundStyle(.secondary)
                    }

                    field("Nome do desafio") {
                        TextField("Ex.: Desafio de Natal", text: $title)
                            .bwInput()
                            .onChange(of: title) { _, newValue in
                                if newValue.count > maxTitleLength {
                                    title = String(newValue.prefix(maxTitleLength))
                                }
                            }
                    }

                    field("Duração") {
                        HStack(spacing: 10) {
                            ForEach(durations, id: \.self) { days in
                                durationChip(days)
                            }
                        }
                    }

                    field("Data de encerramento") {
                        DatePicker("Data de encerramento", selection: $endDate,
                                   in: minEndDate..., displayedComponents: .date)
                            .labelsHidden()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .bwInput()
                    }

                    Text("O código de convite aparece depois que você criar o grupo.")
                        .font(.bwBody(13))
                        .foregroundStyle(.secondary)

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.bwBody(14))
                            .foregroundStyle(.red)
                    }
                }
                .padding(.top, 16)
            }
            .scrollDismissesKeyboard(.interactively)

            Button(action: create) {
                if isSubmitting {
                    ProgressView().tint(.white)
                } else {
                    Text("Criar grupo")
                }
            }
            .buttonStyle(.bwPrimary)
            .disabled(!canSubmit)
        }
        .padding(24)
        .background(.bwBackground)
        .toolbar(.hidden, for: .navigationBar)
    }

    private func field<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(.bwBold(15))
            content()
        }
    }

    private func durationChip(_ days: Int) -> some View {
        let isSelected = selectedDuration == days
        return Button {
            endDate = Calendar.current.date(byAdding: .day, value: days, to: .now) ?? endDate
        } label: {
            Text("\(days) dias")
                .font(.bwBold(15))
                .foregroundStyle(isSelected ? Color.black : Color.primary)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(isSelected ? Color.bwYellow : Color(.secondarySystemGroupedBackground),
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func create() {
        isSubmitting = true
        errorMessage = nil
        Task {
            do {
                let challenge = try await store.createChallenge(
                    title: title, endDate: endDate, targetCheckIns: 20
                )
                onCreated(challenge)
            } catch {
                errorMessage = error.localizedDescription
            }
            isSubmitting = false
        }
    }
}

#Preview {
    NavigationStack {
        CreateChallengeView { _ in }
    }
    .environment(AppStore.preview)
}
