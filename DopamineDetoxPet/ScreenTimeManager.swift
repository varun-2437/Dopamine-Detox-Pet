import Combine
import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings

@MainActor
final class ScreenTimeManager: ObservableObject {
    static let shared = ScreenTimeManager()

    @Published private(set) var authorizationStatus: AuthorizationStatus
    @Published private(set) var todayUsageSeconds = 0
    @Published private(set) var socialMediaUsageSeconds = 0
    @Published private(set) var isMonitoringActive = false
    @Published private(set) var lastErrorMessage: String?
    @Published var activitySelection = FamilyActivitySelection()

    private let authorizationCenter = AuthorizationCenter.shared
    private let managedSettingsStore = ManagedSettingsStore()

    private var sharedDefaults: UserDefaults {
        UserDefaults(suiteName: SharedSettings.appGroupIdentifier) ?? .standard
    }

    private init() {
        authorizationStatus = authorizationCenter.authorizationStatus
        loadSelection()
        fetchTodayUsage()
    }

    var isAuthorized: Bool {
        authorizationStatus == .approved
    }

    var statusTitle: String {
        switch authorizationStatus {
        case .approved:
            return "Authorized"
        case .denied:
            return "Denied"
        case .notDetermined:
            return "Not Requested"
        @unknown default:
            return "Unknown"
        }
    }

    var selectedActivitySummary: String {
        let appCount = activitySelection.applicationTokens.count
        let categoryCount = activitySelection.categoryTokens.count
        let domainCount = activitySelection.webDomainTokens.count

        if appCount + categoryCount + domainCount == 0 {
            return "No tracked apps selected yet."
        }

        return "\(appCount) apps, \(categoryCount) categories, \(domainCount) websites selected"
    }

    var setupMessage: String {
        if let lastErrorMessage {
            return lastErrorMessage
        }
        if isAuthorized {
            return "Permission is granted. Run this on a physical device to receive extension callbacks and real usage updates."
        }
        return "Family Controls permission is not active yet. Request access on-device to enable monitoring."
    }

    func refreshAuthorizationStatus() {
        authorizationStatus = authorizationCenter.authorizationStatus
    }

    func requestAuthorization() async {
        do {
            try await authorizationCenter.requestAuthorization(for: .individual)
            authorizationStatus = authorizationCenter.authorizationStatus
            lastErrorMessage = nil
        } catch {
            authorizationStatus = authorizationCenter.authorizationStatus
            lastErrorMessage = error.localizedDescription
        }
    }

    func fetchTodayUsage() {
        todayUsageSeconds = sharedDefaults.integer(forKey: SharedSettings.Key.todayUsageSeconds)
        socialMediaUsageSeconds = sharedDefaults.integer(forKey: SharedSettings.Key.socialMediaSeconds)
    }

    func updateSelection(_ selection: FamilyActivitySelection) {
        activitySelection = selection
        saveSelection()
    }

    func startMonitoring(thresholdMinutes: Int) {
        guard !activitySelection.applicationTokens.isEmpty ||
                !activitySelection.categoryTokens.isEmpty ||
                !activitySelection.webDomainTokens.isEmpty else {
            lastErrorMessage = "Choose apps, categories, or websites before starting monitoring."
            return
        }

        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )

        let event = DeviceActivityEvent(
            applications: activitySelection.applicationTokens,
            categories: activitySelection.categoryTokens,
            webDomains: activitySelection.webDomainTokens,
            threshold: DateComponents(minute: thresholdMinutes)
        )

        do {
            try DeviceActivityCenter().startMonitoring(
                .daily,
                during: schedule,
                events: [.socialMediaThreshold: event]
            )
            isMonitoringActive = true
            lastErrorMessage = nil
        } catch {
            isMonitoringActive = false
            lastErrorMessage = error.localizedDescription
        }
    }

    func stopMonitoring() {
        DeviceActivityCenter().stopMonitoring()
        isMonitoringActive = false
    }

    func clearShields() {
        managedSettingsStore.shield.applications = nil
        managedSettingsStore.shield.applicationCategories = nil
        managedSettingsStore.shield.webDomains = nil
        managedSettingsStore.shield.webDomainCategories = nil
    }

    func applyShields() {
        managedSettingsStore.shield.applications = activitySelection.applicationTokens

        if activitySelection.categoryTokens.isEmpty {
            managedSettingsStore.shield.applicationCategories = nil
            managedSettingsStore.shield.webDomainCategories = nil
        } else {
            managedSettingsStore.shield.applicationCategories = .specific(activitySelection.categoryTokens)
            managedSettingsStore.shield.webDomainCategories = .specific(activitySelection.categoryTokens)
        }

        managedSettingsStore.shield.webDomains = activitySelection.webDomainTokens
    }

    private func saveSelection() {
        guard let data = try? JSONEncoder().encode(activitySelection) else { return }
        sharedDefaults.set(data, forKey: SharedSettings.Key.familyActivitySelection)
    }

    private func loadSelection() {
        guard let data = sharedDefaults.data(forKey: SharedSettings.Key.familyActivitySelection),
              let decoded = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else {
            return
        }
        activitySelection = decoded
    }
}
