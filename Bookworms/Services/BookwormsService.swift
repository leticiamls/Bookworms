//
//  BookWormsService.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import Foundation

nonisolated protocol BookWormsServiceProtocol: Sendable {
    // User
    func fetchCurrentUser() async throws -> User?
    func saveUser(_ user: User) async throws -> User

    // Challenge
    func fetchActiveChallenge(for userID: UUID) async throws -> Challenge?
    func createChallenge(title: String, endDate: Date, targetCheckIns: Int, creator: User) async throws -> Challenge
    func joinChallenge(code: String, user: User) async throws -> Challenge
    func leaveChallenge(challengeID: UUID, userID: UUID) async throws

    // Check-in
    func fetchCheckIns(challengeID: UUID) async throws -> [CheckIn]
    func createCheckIn(_ checkIn: CheckIn) async throws -> CheckIn
    func deleteCheckIn(id: UUID) async throws
    
    // Comentários
    func fetchComments(checkInID: UUID) async throws -> [Comment]
    func createComment(_ comment: Comment) async throws -> Comment
}
