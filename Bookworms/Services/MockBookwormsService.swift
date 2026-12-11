//
//  MockBookwormsService.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import Foundation

enum BookwormsError: LocalizedError {
    case invalidInviteCode
    case challengeNotFound
    case noActiveChallenge
    case notSignedIn
    case offline
    case cloudUnavailable
    
    var errorDescription: String? {
        switch self {
        case .invalidInviteCode:
            "Digite um código válido com 6 caracteres."
        case .challengeNotFound:
            "Nenhum desafio encontrado com esse código."
        case .noActiveChallenge:
            "Entre em um desafio antes de fazer check-in."
        case .notSignedIn:
            "Entre no iCloud nos Ajustes do iPhone para usar o Bookworms."
        case .offline:
            "Sem conexão com a internet. Tente de novo."
        case .cloudUnavailable:
            "Não foi possível falar com o iCloud agora. Tente de novo em instantes."
        }
    }
}

actor MockBookwormsService: BookWormsServiceProtocol {
    private var currentUser: User?
    private var challenges: [Challenge] = []
    private var checkIns: [CheckIn] = []
    private var comments: [Comment] = []
    private let isPersistent: Bool

    private nonisolated struct Snapshot: Codable {
        var currentUser: User?
        var challenges: [Challenge]
        var checkIns: [CheckIn]
        var comments: [Comment]?
    }

    private static var fileURL: URL {
        URL.documentsDirectory.appending(path: "bookworms-mock.json")
    }

    private func persist() {
        guard isPersistent else { return }
        let snapshot = Snapshot(currentUser: currentUser, challenges: challenges, checkIns: checkIns, comments: comments)
        try? JSONEncoder().encode(snapshot).write(to: Self.fileURL, options: .atomic)
    }
    
    init(seeded: Bool = true, persistent: Bool = true) {
        self.isPersistent = persistent

        if persistent,
           let data = try? Data(contentsOf: Self.fileURL),
           let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) {
            currentUser = snapshot.currentUser
            challenges = snapshot.challenges
            checkIns = snapshot.checkIns
            comments = snapshot.comments ?? []
            return
        }

        guard seeded else { return }
        
        let host = User(id: UUID(), name: "Lucas Rocha", avatarData: nil)
        let friend = User(id: UUID(), name: "Beatriz Lima", avatarData: nil)
        let now = Date()
        let end = Calendar.current.date(byAdding: .day, value: 12, to: now)!
        
        let sample = Challenge(
            id: UUID(), title: "Desafio de Natal", inviteCode: "NATAL7", startDate: Calendar.current.date(byAdding: .day, value: -18, to: now)!, endDate: end, targetCheckIns: 30, members: [host, friend]
        )
        self.challenges = [sample]
        
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: now)!

        self.checkIns = [
            CheckIn(id: UUID(), challengeID: sample.id, userID: friend.id,
                    bookTitle: "A Hora da Estrela", bookAuthor: "Clarice Lispector",
                    postTitle: "Que final!", pagesRead: 32,
                    quote: "Tudo no mundo começou com um sim.",
                    photoData: nil, createdAt: now.addingTimeInterval(-20 * 60)),
            CheckIn(id: UUID(), challengeID: sample.id, userID: host.id,
                    bookTitle: "Dom Casmurro", pagesRead: 18,
                    quote: nil,
                    photoData: nil, createdAt: now.addingTimeInterval(-60 * 60)),
            CheckIn(id: UUID(), challengeID: sample.id, userID: friend.id,
                    bookTitle: "A Hora da Estrela", pagesRead: 25,
                    quote: nil,
                    photoData: nil, createdAt: yesterday),
            CheckIn(id: UUID(), challengeID: sample.id, userID: host.id,
                    bookTitle: "Dom Casmurro", pagesRead: 40,
                    quote: nil,
                    photoData: nil, createdAt: yesterday.addingTimeInterval(-2 * 60 * 60))
        ]
    }
    func fetchCurrentUser() async throws -> User? { currentUser }
    
    func saveUser(_ user: User) async throws -> User {
        currentUser = user
        persist()
        return user
    }
    func fetchActiveChallenge(for userID: UUID) async throws -> Challenge? {
        challenges.first { $0.members.contains(where: { $0.id == userID }) }
    }
    
    func createChallenge(
        title: String,
        endDate: Date,
        targetCheckIns: Int,
        creator: User
    ) async throws -> Challenge {
        // Garante unicidade do código em memória
        var code = InviteHelper.generateCode()
        while challenges.contains(where: { $0.inviteCode == code }) {
            code = InviteHelper.generateCode()
        }
        
        let newChallenge = Challenge(
            id: UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            inviteCode: code,
            startDate: .now,
            endDate: endDate,
            targetCheckIns: targetCheckIns,
            members: [creator]
        )
        challenges.append(newChallenge)
        persist()
        return newChallenge
    }
    
    func joinChallenge(code: String, user: User) async throws -> Challenge {
        let normalized = InviteHelper.normalize(code)
        guard normalized.count == 6 else { throw BookwormsError.invalidInviteCode }
        
        guard let index = challenges.firstIndex(where: { $0.inviteCode == normalized }) else {
            throw BookwormsError.challengeNotFound
        }
        
        if !challenges[index].members.contains(where: { $0.id == user.id }) {
            challenges[index].members.append(user)
        }
        persist()
        return challenges[index]
    }
    
    func leaveChallenge(challengeID: UUID, userID: UUID) async throws {
        guard let index = challenges.firstIndex(where: { $0.id == challengeID }) else { return }
        challenges[index].members.removeAll { $0.id == userID }
        persist()
    }
    
    func fetchCheckIns(challengeID: UUID) async throws -> [CheckIn] {
        checkIns.filter { $0.challengeID == challengeID }
    }
    
    func createCheckIn(_ checkIn: CheckIn) async throws -> CheckIn {
        checkIns.insert(checkIn, at: 0)
        persist()
        return checkIn
    }
    
    func deleteCheckIn(id: UUID) async throws {
        checkIns.removeAll { $0.id == id }
        comments.removeAll { $0.checkInID == id }
        persist()
    }
    
    func fetchComments(checkInID: UUID) async throws -> [Comment] {
        comments
            .filter { $0.checkInID == checkInID }
            .sorted { $0.createdAt < $1.createdAt }
    }

    func createComment(_ comment: Comment) async throws -> Comment {
        comments.append(comment)
        persist()
        return comment
    }
}
