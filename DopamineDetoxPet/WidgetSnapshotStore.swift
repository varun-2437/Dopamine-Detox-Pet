import Foundation
import WidgetKit

enum WidgetSnapshotStore {
    static func writeSnapshot(for pet: Pet, moodEmoji: String, statusMessage: String) {
        guard let defaults = UserDefaults(suiteName: SharedSettings.appGroupIdentifier) else {
            return
        }

        defaults.set(pet.name, forKey: SharedSettings.Key.petName)
        defaults.set(pet.species.emoji, forKey: SharedSettings.Key.petSpeciesEmoji)
        defaults.set(moodEmoji, forKey: SharedSettings.Key.petMoodEmoji)
        defaults.set(pet.health, forKey: SharedSettings.Key.petHealth)
        defaults.set(pet.happiness, forKey: SharedSettings.Key.petHappiness)
        defaults.set(pet.streakDays, forKey: SharedSettings.Key.petStreakDays)
        defaults.set(pet.stage.displayName, forKey: SharedSettings.Key.petStage)
        defaults.set(statusMessage, forKey: SharedSettings.Key.petStatusMessage)
        defaults.set(Date(), forKey: SharedSettings.Key.petUpdatedAt)

        WidgetCenter.shared.reloadTimelines(ofKind: SharedSettings.petStatusWidgetKind)
    }
}
