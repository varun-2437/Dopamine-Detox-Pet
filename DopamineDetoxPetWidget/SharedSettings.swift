import Foundation

enum SharedSettings {
    static let appGroupIdentifier = "group.Murugeshvarun.DopamineDetoxPet.shared"
    static let petStatusWidgetKind = "DopamineDetoxPetStatusWidget"

    enum Key {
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
