import Foundation
import UserNotifications
import NimbusCore

/// One place for local notifications; authorization is requested on first use.
enum Notifier {
    private static var requested = false

    static func commandFinished(tab: String) {
        guard UserDefaults.standard.object(forKey: "notifyOnCommandFinish") as? Bool ?? true else { return }
        let center = UNUserNotificationCenter.current()
        if !requested {
            requested = true
            center.requestAuthorization(options: [.alert, .sound]) { _, _ in }
        }
        let content = UNMutableNotificationContent()
        content.title = "NimbusTerm"
        content.body = L10n.f("Команда завершилась: %@", tab)
        center.add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
    }
}
