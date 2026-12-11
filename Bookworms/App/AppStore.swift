//
//  AppStore.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import Foundation
import Observation

enum AppRoute: Equatable {
    case loading, onboarding, noChallenge, main, offline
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
    var isViewingPost = false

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
    
    var isChallengeFinished: Bool { activeChallenge?.isFinished ?? false }

    func leaveChallenge() async throws {
        guard let user = currentUser, let challenge = activeChallenge else { return }
        try await service.leaveChallenge(challengeID: challenge.id, userID: user.id)
        activeChallenge = nil
        checkIns = []
        route = .noChallenge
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
        route = .loading
        guard let user = try? await service.fetchCurrentUser() else {
            route = .onboarding
            return
        }
        currentUser = user

        do {
            if let challenge = try await service.fetchActiveChallenge(for: user.id) {
                await enterChallenge(challenge)
            } else {
                route = .noChallenge
            }
        } catch {
            route = .offline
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
    
    func updateProfile(name: String, avatarData: Data?) async throws {
        guard var user = currentUser else { return }
        user.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        user.avatarData = avatarData

        let saved = try await service.saveUser(user)
        currentUser = saved

        // Atualiza também a lista de membros, para o feed e o ranking mudarem na hora
        if let index = activeChallenge?.members.firstIndex(where: { $0.id == saved.id }) {
            activeChallenge?.members[index] = saved
        }
    }

    func enterChallenge(_ challenge: Challenge) async {
        activeChallenge = challenge
        checkIns = (try? await service.fetchCheckIns(challengeID: challenge.id)) ?? []
        route = .main
    }

    func addCheckIn(
        book: Book,
        pagesRead: Int,
        readingMinutes: Int?,
        postTitle: String?,
        quote: String?,
        photoData: Data?
    ) async throws -> CheckIn {
        guard let user = currentUser, let challenge = activeChallenge else {
            throw BookwormsError.noActiveChallenge
        }
        let draft = CheckIn(
            id: UUID(),
            challengeID: challenge.id,
            userID: user.id,
            bookTitle: book.title,
            bookAuthor: book.author.nilIfBlank,
            bookTotalPages: book.totalPages,
            bookCoverURL: book.coverURL,
            postTitle: postTitle.nilIfBlank,
            pagesRead: pagesRead,
            readingMinutes: readingMinutes,
            quote: quote.nilIfBlank,
            photoData: photoData,
            createdAt: .now
        )
        let saved = try await service.createCheckIn(draft)
        checkIns.insert(saved, at: 0)
        return saved
    }
    
    func deleteCheckIn(_ checkIn: CheckIn) async throws {
        guard checkIn.userID == currentUser?.id else { return }
        try await service.deleteCheckIn(id: checkIn.id)
        checkIns.removeAll { $0.id == checkIn.id }
    }

    // MARK: - Dados Derivados (Alimentam Home, Leaderboard e Perfil)

    /// Livros do usuário atual, do mais recente para o mais antigo, sem repetir.
    var currentUserBooks: [Book] {
        guard let id = currentUser?.id else { return [] }
        var seen = Set<Book>()
        return checkIns
            .filter { $0.userID == id }
            .sorted { $0.createdAt > $1.createdAt }
            .map(\.book)
            .filter { seen.insert($0).inserted }
    }
    
    /// Ranking: mais páginas primeiro. Empate: ordem alfabética.
    var leaderboard: [ParticipantStats] {
        guard let challenge = activeChallenge else { return [] }
        let grouped = Dictionary(grouping: checkIns, by: \.userID)

        let sorted = challenge.members
            .map { member in
                let userCheckIns = grouped[member.id] ?? []
                return (
                    user: member,
                    checkIns: userCheckIns.count,
                    pages: userCheckIns.reduce(0) { $0 + $1.pagesRead },
                    streak: Self.calculateStreak(from: userCheckIns)
                )
            }
            .sorted {
                if $0.pages != $1.pages { return $0.pages > $1.pages }
                return $0.user.name.localizedCompare($1.user.name) == .orderedAscending
            }

        return sorted.enumerated().map { index, item in
            ParticipantStats(
                user: item.user,
                rank: index + 1,
                totalCheckIns: item.checkIns,
                totalPages: item.pages,
                currentStreak: item.streak
            )
        }
    }

    var currentUserStats: ParticipantStats? {
        guard let id = currentUser?.id else { return nil }
        return leaderboard.first { $0.user.id == id }
    }
    
    func stats(for userID: UUID) -> ParticipantStats? {
        leaderboard.first { $0.user.id == userID }
    }

    func readingDays(for userID: UUID) -> Set<Date> {
        Set(checkIns.filter { $0.userID == userID }.map(\.dayBucket))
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
    
    func bookProgress(at checkIn: CheckIn) -> (read: Int, total: Int)? {
        guard let total = checkIn.bookTotalPages, total > 0 else { return nil }
        let read = checkIns
            .filter {
                $0.userID == checkIn.userID
                && $0.bookTitle.localizedCaseInsensitiveCompare(checkIn.bookTitle) == .orderedSame
                && $0.createdAt <= checkIn.createdAt
            }
            .reduce(0) { $0 + $1.pagesRead }
        return (min(read, total), total)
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
    
    // MARK: - Comentários

    func fetchComments(for checkIn: CheckIn) async throws -> [Comment] {
        try await service.fetchComments(checkInID: checkIn.id)
    }

    func addComment(_ text: String, to checkIn: CheckIn) async throws -> Comment {
        guard let user = currentUser else { throw BookwormsError.noActiveChallenge }
        let comment = Comment(
            id: UUID(),
            checkInID: checkIn.id,
            userID: user.id,
            text: text.trimmingCharacters(in: .whitespacesAndNewlines),
            createdAt: .now
        )
        return try await service.createComment(comment)
    }

    func member(id: UUID) -> User? {
        activeChallenge?.members.first { $0.id == id }
    }
    
    /// Recarrega o desafio (novos membros) e os check-ins, sem apagar nada se falhar.
    func refresh() async {
        guard let user = currentUser, activeChallenge != nil else { return }

        if let challenge = try? await service.fetchActiveChallenge(for: user.id) {
            activeChallenge = challenge
        }
        if let id = activeChallenge?.id,
           let fresh = try? await service.fetchCheckIns(challengeID: id) {
            checkIns = fresh
        }
    }
}
