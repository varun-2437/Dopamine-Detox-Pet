import Foundation
import SwiftData

@Model
final class DailyLog {
    var id: UUID
    var date: Date
    var totalScreenTimeSeconds: Int
    var socialMediaSeconds: Int
    var productiveAppSeconds: Int
    var offlineSeconds: Int
    var petHealthAtEndOfDay: Double
    var petHappinessAtEndOfDay: Double
    var xpEarned: Int
    var eventsLog: [String]

    init(date: Date = .now) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.totalScreenTimeSeconds = 0
        self.socialMediaSeconds = 0
        self.productiveAppSeconds = 0
        self.offlineSeconds = 0
        self.petHealthAtEndOfDay = 100
        self.petHappinessAtEndOfDay = 100
        self.xpEarned = 0
        self.eventsLog = []
    }
}
