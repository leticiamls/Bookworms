//
//  ReminderService.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 10/12/26.
//
import UserNotifications

enum ReminderService {
    private static let id = "daily-reading-reminder"

    static func scheduleDailyReminder(hour: Int = 20, minute: Int = 0) async {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return }

        let content = UNMutableNotificationContent()
        content.title = "Hora da leitura 📚"
        content.body = "Leu hoje? Registre suas páginas e não deixe a turma passar na frente."
        content.sound = .default

        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        center.removePendingNotificationRequests(withIdentifiers: [id])
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
