import DeviceActivity
import Foundation

enum SharedSettings {
    static let appGroupIdentifier = "group.Murugeshvarun.DopamineDetoxPet.shared"

    enum Key {
        static let todayUsageSeconds = "todayUsageSeconds"
        static let socialMediaSeconds = "socialMediaSeconds"
    }
}

extension DeviceActivityName {
    static let daily = Self("daily")
}

extension DeviceActivityEvent.Name {
    static let socialMediaThreshold = Self("socialMediaThreshold")
}
