import Foundation
import SwiftData

@Model
final class AppConfig {
    var dailyScreenTimeLimit: Int
    var monitoringThresholdMinutes: Int
    var trackedBadApps: [String]
    var trackedGoodApps: [String]
    var notificationsEnabled: Bool
    var petCheckInFrequency: Int
    var hasCompletedOnboarding: Bool
    var hasGrantedScreenTimePermission: Bool

    init() {
        self.dailyScreenTimeLimit = 7_200
        self.monitoringThresholdMinutes = 30
        self.trackedBadApps = [
            "com.instagram.Instagram",
            "com.zhiliaoapp.musically",
            "com.atebits.Tweetie2",
            "com.google.ios.youtube",
            "com.facebook.Facebook"
        ]
        self.trackedGoodApps = [
            "com.apple.iBooks",
            "com.apple.mobilenotes",
            "com.duolingo.duolingo"
        ]
        self.notificationsEnabled = true
        self.petCheckInFrequency = 30
        self.hasCompletedOnboarding = false
        self.hasGrantedScreenTimePermission = false
    }
}
