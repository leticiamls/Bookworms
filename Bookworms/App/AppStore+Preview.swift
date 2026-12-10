//
//  AppStore+Preview.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 07/12/26.
//
import Foundation
import SwiftUI

#if DEBUG
extension AppStore {
    /// Store pronto para Previews: usuário, desafio ativo e feed com dados.
    static var preview: AppStore {
        let now = Date()
        let cal = Calendar.current
        let me = User(id: UUID(), name: "Letícia Marreiro")
        let friend = User(id: UUID(), name: "Beatriz Lima")
        
        let challenge = Challenge(
            id: UUID(), title: "Desafio de Natal", inviteCode: "NATAL7",
            startDate: cal.date(byAdding: .day, value: -18, to: now)!,
            endDate: cal.date(byAdding: .day, value: 12, to: now)!,
            targetCheckIns: 30, members: [me, friend]
        )
        let yesterday = cal.date(byAdding: .day, value: -1, to: now)!
        
        let store = AppStore(service: MockBookwormsService(seeded: false, persistent: false))
        store.currentUser = me
        store.activeChallenge = challenge
        store.checkIns = [
            CheckIn(id: UUID(), challengeID: challenge.id, userID: me.id,
                    bookTitle: "Torto Arado", pagesRead: 42, quote: nil,
                    photoData: nil, createdAt: now.addingTimeInterval(-30 * 60)),
            CheckIn(id: UUID(), challengeID: challenge.id, userID: friend.id,
                    bookTitle: "A Hora da Estrela", bookAuthor: "Clarice Lispector",
                    postTitle: "Que final!", pagesRead: 25,
                    quote: "Tudo no mundo começou com um sim.",
                    photoData: nil, createdAt: now.addingTimeInterval(-2 * 60 * 60)),
            CheckIn(id: UUID(), challengeID: challenge.id, userID: me.id,
                    bookTitle: "Torto Arado", pagesRead: 30, quote: nil,
                    photoData: nil, createdAt: yesterday)
        ]
        store.route = .main
        return store
    }
}
#endif

