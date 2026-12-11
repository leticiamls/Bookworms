//
//  Cloudkit.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 09/12/26.
//
import CloudKit

nonisolated enum RecordType {
    static let profile = "Profile"
    static let challenge = "Challenge"
    static let membership = "Membership"
    static let checkIn = "CheckIn"
    static let comment = "Comment"
}

// MARK: - Fotos (CKAsset)

nonisolated extension CKAsset {
    static func make(from data: Data?) -> CKAsset? {
        guard let data else { return nil }
        let url = URL.temporaryDirectory.appending(path: UUID().uuidString + ".jpg")
        do {
            try data.write(to: url)
            return CKAsset(fileURL: url)
        } catch {
            return nil
        }
    }
}

nonisolated extension CKRecord {
    func assetData(_ key: String) -> Data? {
        guard let url = (self[key] as? CKAsset)?.fileURL else { return nil }
        return try? Data(contentsOf: url)
    }
}

// MARK: - User

nonisolated extension User {
    init?(record: CKRecord) {
        guard let id = UUID(uuidString: record.recordID.recordName),
              let name = record["name"] as? String else { return nil }
        self.init(id: id, name: name, avatarData: record.assetData("avatar"))
    }

    func makeRecord() -> CKRecord {
        let record = CKRecord(recordType: RecordType.profile,
                              recordID: CKRecord.ID(recordName: id.uuidString))
        record["name"] = name
        record["avatar"] = CKAsset.make(from: avatarData)
        return record
    }
}

// MARK: - Challenge

nonisolated extension Challenge {
    init?(record: CKRecord, members: [User]) {
        guard let id = UUID(uuidString: record.recordID.recordName),
              let title = record["title"] as? String,
              let inviteCode = record["inviteCode"] as? String,
              let startDate = record["startDate"] as? Date,
              let endDate = record["endDate"] as? Date,
              let target = record["targetCheckIns"] as? Int else { return nil }
        self.init(id: id, title: title, inviteCode: inviteCode,
                  startDate: startDate, endDate: endDate,
                  targetCheckIns: target, members: members)
    }

    func makeRecord() -> CKRecord {
        let record = CKRecord(recordType: RecordType.challenge,
                              recordID: CKRecord.ID(recordName: id.uuidString))
        record["title"] = title
        record["inviteCode"] = inviteCode
        record["startDate"] = startDate
        record["endDate"] = endDate
        record["targetCheckIns"] = targetCheckIns
        return record
    }
}

// MARK: - Membership

nonisolated enum MembershipRecord {
    static func make(challengeID: UUID, userID: UUID) -> CKRecord {
        let name = "\(challengeID.uuidString)-\(userID.uuidString)"
        let record = CKRecord(recordType: RecordType.membership,
                              recordID: CKRecord.ID(recordName: name))
        record["challengeID"] = challengeID.uuidString
        record["userID"] = userID.uuidString
        return record
    }
}

// MARK: - CheckIn

nonisolated extension CheckIn {
    init?(record: CKRecord) {
        guard let id = UUID(uuidString: record.recordID.recordName),
              let challengeID = (record["challengeID"] as? String).flatMap(UUID.init),
              let userID = (record["userID"] as? String).flatMap(UUID.init),
              let bookTitle = record["bookTitle"] as? String,
              let pagesRead = record["pagesRead"] as? Int,
              let createdAt = record["createdAt"] as? Date else { return nil }
        self.init(id: id, challengeID: challengeID, userID: userID,
                  bookTitle: bookTitle,
                  bookAuthor: record["bookAuthor"] as? String,
                  bookTotalPages: record["bookTotalPages"] as? Int,
                  bookCoverURL: (record["bookCoverURL"] as? String).flatMap(URL.init(string:)),
                  postTitle: record["postTitle"] as? String,
                  pagesRead: pagesRead,
                  readingMinutes: record["readingMinutes"] as? Int,
                  quote: record["quote"] as? String,
                  photoData: record.assetData("photo"),
                  createdAt: createdAt)
    }

    func makeRecord() -> CKRecord {
        let record = CKRecord(recordType: RecordType.checkIn,
                              recordID: CKRecord.ID(recordName: id.uuidString))
        record["challengeID"] = challengeID.uuidString
        record["userID"] = userID.uuidString
        record["bookTitle"] = bookTitle
        record["bookAuthor"] = bookAuthor
        record["bookTotalPages"] = bookTotalPages
        record["bookCoverURL"] = bookCoverURL?.absoluteString
        record["postTitle"] = postTitle
        record["pagesRead"] = pagesRead
        record["readingMinutes"] = readingMinutes
        record["quote"] = quote
        record["photo"] = CKAsset.make(from: photoData)
        record["createdAt"] = createdAt
        return record
    }
}

// MARK: - Comment

nonisolated extension Comment {
    init?(record: CKRecord) {
        guard let id = UUID(uuidString: record.recordID.recordName),
              let checkInID = (record["checkInID"] as? String).flatMap(UUID.init),
              let userID = (record["userID"] as? String).flatMap(UUID.init),
              let text = record["text"] as? String,
              let createdAt = record["createdAt"] as? Date else { return nil }
        self.init(id: id, checkInID: checkInID, userID: userID, text: text, createdAt: createdAt)
    }

    func makeRecord() -> CKRecord {
        let record = CKRecord(recordType: RecordType.comment,
                              recordID: CKRecord.ID(recordName: id.uuidString))
        record["checkInID"] = checkInID.uuidString
        record["userID"] = userID.uuidString
        record["text"] = text
        record["createdAt"] = createdAt
        return record
    }
}
