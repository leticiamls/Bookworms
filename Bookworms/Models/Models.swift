//
//  Models.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import Foundation

struct User: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var avatarData: Data?

    var initials: String {
        let letters = name.split(separator: " ").prefix(2).compactMap(\.first)
        return letters.isEmpty ? "BW" : String(letters).uppercased()
    }
}

struct Challenge: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var title: String
    var inviteCode: String      // 6 chars, ex: "NATAL7"
    var startDate: Date
    var endDate: Date
    var targetCheckIns: Int 
    var members: [User]

    func daysRemaining(from now: Date = .now) -> Int {
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: endDate)).day ?? 0
        return max(0, days)
    }
    
    var isFinished: Bool { Date.now >= endDate }
    
    func timeProgress(at now: Date = .now) -> Double {
        let total = endDate.timeIntervalSince(startDate)
        guard total > 0 else { return 1 }
        return min(max(now.timeIntervalSince(startDate) / total, 0), 1)
    }
}

struct CheckIn: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let challengeID: UUID
    let userID: UUID
    var bookTitle: String
    var bookAuthor: String? = nil
    var bookTotalPages: Int? = nil
    var bookCoverURL: URL? = nil
    var postTitle: String? = nil
    var pagesRead: Int
    var readingMinutes: Int? = nil
    var quote: String?
    var photoData: Data?
    let createdAt: Date

    var dayBucket: Date { Calendar.current.startOfDay(for: createdAt) }
}

struct Comment: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let checkInID: UUID
    let userID: UUID
    var text: String
    let createdAt: Date
}

struct ParticipantStats: Identifiable, Hashable, Sendable {
    let user: User
    let rank: Int
    let totalCheckIns: Int
    let totalPages: Int
    let currentStreak: Int

    var id: UUID { user.id }
}

nonisolated enum InviteHelper {
    private static let alphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")

    static func generateCode(length: Int = 6) -> String {
        String((0..<length).compactMap { _ in alphabet.randomElement() })
    }

    static func normalize(_ raw: String) -> String {
        raw.uppercased()
            .filter { $0.isLetter || $0.isNumber }
    }

    /// Aceita:
    /// - bookworms://join/NATAL7
    /// - https://bookworms.app/join/NATAL7
    /// - bookworms://join?code=NATAL7
    
    static func extractCode(from url: URL) -> String? {
        if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
           let queryCode = components.queryItems?.first(where: { $0.name == "code" })?.value {
            let normalized = normalize(queryCode)
            return normalized.count == 6 ? normalized : nil
        }

        // Caso custom scheme: bookworms://join/NATAL7 -> host == "join"
        if url.host?.lowercased() == "join" {
            let candidate = normalize(url.lastPathComponent)
            return candidate.count == 6 ? candidate : nil
        }

        // Caso Universal Link: https://bookworms.app/join/NATAL7
        let parts = url.pathComponents.filter { $0 != "/" }
        if let joinIndex = parts.firstIndex(where: { $0.lowercased() == "join" }),
           parts.indices.contains(joinIndex + 1) {
            let candidate = normalize(parts[joinIndex + 1])
            return candidate.count == 6 ? candidate : nil
        }

        return nil
    }
}

extension Challenge {
    /// Troque para "https://seudominio.com/join/\(inviteCode)" quando ativar Universal Links
    var inviteURL: URL {
        URL(string: "bookworms://join/\(inviteCode)")!
    }

    var inviteShareText: String {
        """
        Vem participar do desafio "\(title)" no BookWorms! 📚
        Código: \(inviteCode)
        Link: \(inviteURL.absoluteString)
        """
    }
}

struct Book: Hashable, Codable, Sendable {
    var title: String
    var author: String?
    var totalPages: Int? = nil
    var coverURL: URL? = nil
}

extension CheckIn {
    var book: Book {
        Book(title: bookTitle, author: bookAuthor, totalPages: bookTotalPages, coverURL: bookCoverURL)
    }
}

extension Challenge {
    var daysRemainingText: String {
        switch daysRemaining() {
        case 0: "Último dia!"
        case 1: "Falta 1 dia"
        case let days: "Faltam \(days) dias"
        }
    }
}
