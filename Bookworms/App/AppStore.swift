//
//  AppStore.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import Foundation
import Observation

enum AppRoute: Equatable {
    case loading, onboarding, noChallenge, main
}

@MainActor
@Observable
final class AppStore {
    var pendingInviteCode: String?
    var inviteErrorMessage: String?
    var route: AppRoute = .loading
    var currentUser: User?
    var activeChallenge: Challenge?
    var checkIns: [CheckIn] = []

    let service: any BookWormsServiceProtocol

    init(service: any BookWormsServiceProtocol = MockBookwormsService()) {
        self.service = service
    }

    // MARK: - Fluxos Principais

    func createChallenge(title: String, endDate: Date, targetCheckIns: Int) async throws -> Challenge {
        guard let user = currentUser else { throw BookwormsError.challengeNotFound }
        let created = try await service.createChallenge(
            title: title,
            endDate: endDate,
            targetCheckIns: targetCheckIns,
            creator: user
        )
        return created
    }
    
    func joinChallenge(code: String) async throws {
        guard let user = currentUser else {
            // Ainda não fez onboarding: guarda o código para entrar depois
            pendingInviteCode = InviteHelper.normalize(code)
            return
        }
        let challenge = try await service.joinChallenge(code: code, user: user)
        pendingInviteCode = nil
        await enterChallenge(challenge)
    }
    
    func handleIncomingURL(_ url: URL) async {
        guard let code = InviteHelper.extractCode(from: url) else { return }

        // Se usuário já existe, entra direto no grupo
        if currentUser != nil {
            do {
                try await joinChallenge(code: code)
            } catch {
                inviteErrorMessage = error.localizedDescription
            }
        } else {
            // Ainda está no Onboarding -> salva para usar ao finalizar cadastro
            pendingInviteCode = code
        }
    }
    
    func bootstrap() async {
        guard let user = try? await service.fetchCurrentUser() else {
            route = .onboarding
            return
        }
        currentUser = user

        if let challenge = try? await service.fetchActiveChallenge(for: user.id) {
            await enterChallenge(challenge)
        } else {
            route = .noChallenge
        }
    }

    func completeOnboarding(name: String, avatarData: Data?) async throws {
        let user = User(id: UUID(), name: name.trimmingCharacters(in: .whitespaces), avatarData: avatarData)
        currentUser = try await service.saveUser(user)

        if let code = pendingInviteCode {
            do {
                try await joinChallenge(code: code)
                return
            } catch {
                inviteErrorMessage = error.localizedDescription
                pendingInviteCode = nil
            }
        }
        route = .noChallenge
    }

    func enterChallenge(_ challenge: Challenge) async {
        activeChallenge = challenge
        checkIns = (try? await service.fetchCheckIns(challengeID: challenge.id)) ?? []
        route = .main
    }

    func addCheckIn(bookTitle: String, pagesRead: Int, quote: String?, photoData: Data?) async throws -> CheckIn {
        guard let user = currentUser, let challenge = activeChallenge else {
            throw NSError(domain: "BookWorms", code: 1)
        }
        let draft = CheckIn(
            id: UUID(),
            challengeID: challenge.id,
            userID: user.id,
            bookTitle: bookTitle,
            pagesRead: pagesRead,
            quote: quote?.isEmpty == true ? nil : quote,
            photoData: photoData,
            createdAt: .now
        )
        let saved = try await service.createCheckIn(draft)
        checkIns.insert(saved, at: 0)
        return saved
    }

    // MARK: - Dados Derivados (Alimentam Home, Leaderboard e Perfil)

    /// Ranking ordenado (Top 3 = prefix(3), lista 4º+ = dropFirst(3))
    var leaderboard: [ParticipantStats] {
        guard let challenge = activeChallenge else { return [] }
        let grouped = Dictionary(grouping: checkIns, by: \.userID)

        let unsorted = challenge.members.map { member -> (User, Int, Int, Int) in
            let userCheckIns = grouped[member.id] ?? []
            let count = userCheckIns.count
            let pages = userCheckIns.reduce(0) { $0 + $1.pagesRead }
            let streak = Self.calculateStreak(from: userCheckIns)
            return (member, count, pages, streak)
        }
        .sorted { ($0.1, $0.2) > ($1.1, $1.2) } // Desempate por páginas lidas

        return unsorted.enumerated().map { index, item in
            ParticipantStats(
                user: item.0,
                rank: index + 1,
                totalCheckIns: item.1,
                totalPages: item.2,
                currentStreak: item.3
            )
        }
    }

    var currentUserStats: ParticipantStats? {
        guard let id = currentUser?.id else { return nil }
        return leaderboard.first { $0.user.id == id }
    }

    /// Dias lidos pelo usuário atual (para destacar no calendário do Perfil)
    var currentUserReadingDays: Set<Date> {
        guard let id = currentUser?.id else { return [] }
        return Set(checkIns.filter { $0.userID == id }.map(\.dayBucket))
    }

    /// Feed agrupado por dia ("Hoje", "Ontem", data)
    var groupedFeed: [(day: Date, items: [CheckIn])] {
        Dictionary(grouping: checkIns, by: \.dayBucket)
            .sorted { $0.key > $1.key }
            .map { (day: $0.key, items: $0.value.sorted { $0.createdAt > $1.createdAt }) }
    }

    func author(for checkIn: CheckIn) -> User? {
        activeChallenge?.members.first { $0.id == checkIn.userID }
    }

    private static func calculateStreak(from checkIns: [CheckIn]) -> Int {
        let cal = Calendar.current
        let days = Set(checkIns.map(\.dayBucket))
        guard !days.isEmpty else { return 0 }

        var cursor = cal.startOfDay(for: .now)
        if !days.contains(cursor), let yesterday = cal.date(byAdding: .day, value: -1, to: cursor), days.contains(yesterday) {
            cursor = yesterday
        }

        var streak = 0
        while days.contains(cursor) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }
}
