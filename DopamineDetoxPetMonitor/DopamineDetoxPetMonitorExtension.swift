import DeviceActivity
import Foundation
import UserNotifications

final class DopamineDetoxPetMonitorExtension: DeviceActivityMonitor {
    private let sharedDefaults = UserDefaults(suiteName: SharedSettings.appGroupIdentifier)

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        sharedDefaults?.set(0, forKey: SharedSettings.Key.todayUsageSeconds)
        sharedDefaults?.set(0, forKey: SharedSettings.Key.socialMediaSeconds)
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        sendNotification(
            title: "Daily recap ready",
            body: "Your pet has a fresh screen time summary."
        )
    }

    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)

        let currentSocialSeconds = sharedDefaults?.integer(forKey: SharedSettings.Key.socialMediaSeconds) ?? 0
        let updatedSocialSeconds = currentSocialSeconds + 1_800

        sharedDefaults?.set(updatedSocialSeconds, forKey: SharedSettings.Key.socialMediaSeconds)
        sharedDefaults?.set(updatedSocialSeconds, forKey: SharedSettings.Key.todayUsageSeconds)

        sendNotification(
            title: "Your pet is getting sad",
            body: "You crossed a social media threshold. Time to log off."
        )
    }

    private func sendNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }
}
