import DeviceActivity
import Foundation

enum SharedSettings {
    static let appGroupIdentifier = "group.Murugeshvarun.DopamineDetoxPet.shared"
    static let petStatusWidgetKind = "DopamineDetoxPetStatusWidget"

    enum Key {
        static let todayUsageSeconds = "todayUsageSeconds"
        static let socialMediaSeconds = "socialMediaSeconds"
        static let familyActivitySelection = "familyActivitySelection"
        static let petName = "petName"
        static let petSpeciesEmoji = "petSpeciesEmoji"
        static let petMoodEmoji = "petMoodEmoji"
        static let petHealth = "petHealth"
        static let petHappiness = "petHappiness"
        static let petStreakDays = "petStreakDays"
        static let petStage = "petStage"
        static let petStatusMessage = "petStatusMessage"
        static let petUpdatedAt = "petUpdatedAt"
    }
}

extension DeviceActivityName {
    static let daily = Self("daily")
}

extension DeviceActivityEvent.Name {
    static let socialMediaThreshold = Self("socialMediaThreshold")
}
