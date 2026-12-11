//
//  CloudKitBookwormsService.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 09/12/26.
//
import CloudKit

actor CloudKitBookwormsService: BookWormsServiceProtocol {
    private let database = CKContainer(
        identifier: "iCloud.com.leticiamarreirolopessilva.Bookworms"
    ).publicCloudDatabase
    private let userKey = "currentUser"

    // MARK: - User

    func fetchCurrentUser() async throws -> User? {
        guard let data = UserDefaults.standard.data(forKey: userKey) else { return nil }
        return try? JSONDecoder().decode(User.self, from: data)
    }

    func saveUser(_ user: User) async throws -> User {
        try await save([user.makeRecord()])
        UserDefaults.standard.set(try JSONEncoder().encode(user), forKey: userKey)
        return user
    }

    // MARK: - Challenge

    func fetchActiveChallenge(for userID: UUID) async throws -> Challenge? {
        let memberships = try await query(RecordType.membership,
                                          NSPredicate(format: "userID == %@", userID.uuidString))
        let ids = memberships
            .compactMap { $0["challengeID"] as? String }
            .map { CKRecord.ID(recordName: $0) }
        guard !ids.isEmpty else { return nil }

        let records = try await fetchRecords(ids)
        let latest = records.max {
            ($0["endDate"] as? Date ?? .distantPast) < ($1["endDate"] as? Date ?? .distantPast)
        }
        guard let latest else { return nil }
        return try await loadChallenge(latest)
    }

    func createChallenge(title: String, endDate: Date, targetCheckIns: Int, creator: User) async throws -> Challenge {
        var code = InviteHelper.generateCode()
        while try await codeExists(code) {
            code = InviteHelper.generateCode()
        }

        let challenge = Challenge(
            id: UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            inviteCode: code,
            startDate: .now,
            endDate: endDate,
            targetCheckIns: targetCheckIns,
            members: [creator]
        )
        try await save([
            challenge.makeRecord(),
            MembershipRecord.make(challengeID: challenge.id, userID: creator.id)
        ])
        return challenge
    }

    func joinChallenge(code: String, user: User) async throws -> Challenge {
        let normalized = InviteHelper.normalize(code)
        guard normalized.count == 6 else { throw BookwormsError.invalidInviteCode }

        let found = try await query(RecordType.challenge,
                                    NSPredicate(format: "inviteCode == %@", normalized))
        guard let record = found.first,
              let challengeID = UUID(uuidString: record.recordID.recordName) else {
            throw BookwormsError.challengeNotFound
        }

        try await save([MembershipRecord.make(challengeID: challengeID, userID: user.id)])
        guard let challenge = try await loadChallenge(record) else {
            throw BookwormsError.challengeNotFound
        }
        return challenge
    }
    
    func leaveChallenge(challengeID: UUID, userID: UUID) async throws {
        let name = "\(challengeID.uuidString)-\(userID.uuidString)"
        do {
            _ = try await database.modifyRecords(saving: [], deleting: [CKRecord.ID(recordName: name)])
        } catch let error as CKError {
            throw BookwormsError(error)
        }
    }

    // MARK: - Check-in

    func fetchCheckIns(challengeID: UUID) async throws -> [CheckIn] {
        try await query(RecordType.checkIn,
                        NSPredicate(format: "challengeID == %@", challengeID.uuidString))
            .compactMap(CheckIn.init(record:))
            .sorted { $0.createdAt > $1.createdAt }
    }

    func createCheckIn(_ checkIn: CheckIn) async throws -> CheckIn {
        try await save([checkIn.makeRecord()])
        return checkIn
    }
    
    func deleteCheckIn(id: UUID) async throws {
        do {
            _ = try await database.modifyRecords(
                saving: [],
                deleting: [CKRecord.ID(recordName: id.uuidString)]
            )
        } catch let error as CKError {
            throw BookwormsError(error)
        }
    }

    // MARK: - Comentários

    func fetchComments(checkInID: UUID) async throws -> [Comment] {
        try await query(RecordType.comment,
                        NSPredicate(format: "checkInID == %@", checkInID.uuidString))
            .compactMap(Comment.init(record:))
            .sorted { $0.createdAt < $1.createdAt }
    }

    func createComment(_ comment: Comment) async throws -> Comment {
        try await save([comment.makeRecord()])
        return comment
    }
    
    // MARK: - Helpers

    private func loadChallenge(_ record: CKRecord) async throws -> Challenge? {
        
        let memberships = try await query(RecordType.membership,
                                          NSPredicate(format: "challengeID == %@", record.recordID.recordName))
        let userIDs = memberships
            .compactMap { $0["userID"] as? String }
            .map { CKRecord.ID(recordName: $0) }

        var members: [User] = []
        if !userIDs.isEmpty {
            members = try await fetchRecords(userIDs)
                .compactMap(User.init(record:))
                .sorted { $0.name < $1.name }
        }
        return Challenge(record: record, members: members)
    }

    private func codeExists(_ code: String) async throws -> Bool {
        try await !query(RecordType.challenge,
                         NSPredicate(format: "inviteCode == %@", code)).isEmpty
    }

    private func fetchRecords(_ ids: [CKRecord.ID]) async throws -> [CKRecord] {
        do {
            return try await database.records(for: ids).values.compactMap { try? $0.get() }
        } catch let error as CKError {
            throw BookwormsError(error)
        }
    }

    private func query(_ type: String, _ predicate: NSPredicate) async throws -> [CKRecord] {
        do {
            var (results, cursor) = try await database.records(matching: CKQuery(recordType: type, predicate: predicate))
            var records = results.compactMap { try? $0.1.get() }

            while let next = cursor {
                (results, cursor) = try await database.records(continuingMatchFrom: next)
                records += results.compactMap { try? $0.1.get() }
            }
            return records
        } catch let error as CKError {
            throw BookwormsError(error)
        }
    }

    private func save(_ records: [CKRecord]) async throws {
        do {
            let result = try await database.modifyRecords(saving: records, deleting: [], savePolicy: .allKeys)
            for (_, saveResult) in result.saveResults {
                _ = try saveResult.get()
            }
        } catch let error as CKError {
            throw BookwormsError(error)
        }
    }
}

nonisolated extension BookwormsError {
    init(_ error: CKError) {
        switch error.code {
        case .notAuthenticated:
            self = .notSignedIn
        case .networkUnavailable, .networkFailure:
            self = .offline
        default:
            self = .cloudUnavailable
        }
    }
}
