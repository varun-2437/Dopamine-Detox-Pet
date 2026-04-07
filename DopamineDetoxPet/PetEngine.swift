import Combine
import Foundation

@MainActor
final class PetEngine: ObservableObject {
    static let shared = PetEngine()

    @Published private(set) var currentMood: PetMood = .happy
    @Published private(set) var statusMessage = "Your pet is waiting for better habits."

    enum PetMood: String {
        case ecstatic
        case happy
        case neutral
        case sad
        case distressed
        case dying
        case dead

        var emoji: String {
            switch self {
            case .ecstatic: return "🥰"
            case .happy: return "😊"
            case .neutral: return "😐"
            case .sad: return "😢"
            case .distressed: return "😰"
            case .dying: return "🥺"
            case .dead: return "💀"
            }
        }
    }

    func refresh(pet: Pet) {
        updateHunger(for: pet)
        recalculateVitals(for: pet)
    }

    func recordScrollSession(minutes: Int, pet: Pet, log: DailyLog) {
        let seconds = max(0, minutes) * 60
        pet.todayScreenTimeSeconds += seconds
        log.totalScreenTimeSeconds += seconds
        log.socialMediaSeconds += seconds
        log.eventsLog.insert("Scrolled for \(minutes) minutes", at: 0)
        recalculateVitals(for: pet, log: log)
    }

    func recordOfflineSession(minutes: Int, pet: Pet, log: DailyLog) {
        let safeMinutes = max(0, minutes)
        let seconds = safeMinutes * 60
        pet.todayOfflineSeconds += seconds
        pet.lastFedAt = .now
        pet.hunger = max(0, pet.hunger - Double(safeMinutes) * 2.5)
        pet.xp += safeMinutes * 2
        pet.happiness = min(100, pet.happiness + Double(safeMinutes) * 0.3)
        log.offlineSeconds += seconds
        log.xpEarned += safeMinutes * 2
        log.eventsLog.insert("Stayed offline for \(safeMinutes) minutes", at: 0)
        recalculateVitals(for: pet, log: log)
    }

    func resetToday(for pet: Pet, log: DailyLog) {
        pet.todayScreenTimeSeconds = 0
        pet.todayOfflineSeconds = 0
        log.totalScreenTimeSeconds = 0
        log.socialMediaSeconds = 0
        log.offlineSeconds = 0
        log.eventsLog = []
        refresh(pet: pet)
        sync(log: log, with: pet)
    }

    func progressTowardNextStage(for pet: Pet) -> Double {
        guard let nextStage = EvolutionStage(rawValue: pet.stage.rawValue + 1) else {
            return 1
        }

        let currentFloor = pet.stage.xpRequired
        let required = max(1, nextStage.xpRequired - currentFloor)
        let progressed = pet.xp - currentFloor
        return min(1, max(0, Double(progressed) / Double(required)))
    }

    private func updateHunger(for pet: Pet) {
        let hoursSinceLastFed = Date().timeIntervalSince(pet.lastFedAt) / 3_600
        pet.hunger = min(100, max(pet.hunger, 20 + hoursSinceLastFed * 8))
    }

    private func recalculateVitals(for pet: Pet, log: DailyLog? = nil) {
        let badMinutes = Double(pet.todayScreenTimeSeconds) / 60
        let offlineMinutes = Double(pet.todayOfflineSeconds) / 60
        let healthPenalty = min(85, badMinutes * 1.6)
        let offlineBoost = min(24, offlineMinutes * 0.18)
        let hungerPenalty = max(0, pet.hunger - 40) * 0.45
        let happinessPenalty = min(90, badMinutes * 1.9)
        let happinessBoost = min(20, offlineMinutes * 0.12) + Double(pet.streakDays * 4)

        pet.health = max(0, min(100, 100 - healthPenalty + offlineBoost - hungerPenalty))
        pet.happiness = max(0, min(100, 92 - happinessPenalty + happinessBoost))

        if pet.health <= 0 {
            pet.isDead = true
        }

        if pet.todayScreenTimeSeconds <= pet.dailyLimit {
            pet.streakDays = max(pet.streakDays, 1)
        } else {
            pet.streakDays = 0
        }

        checkEvolution(for: pet)
        currentMood = mood(for: pet)
        statusMessage = message(for: pet, badMinutes: badMinutes)

        if let log {
            sync(log: log, with: pet)
        }
    }

    private func sync(log: DailyLog, with pet: Pet) {
        log.petHealthAtEndOfDay = pet.health
        log.petHappinessAtEndOfDay = pet.happiness
    }

    private func checkEvolution(for pet: Pet) {
        guard !pet.isDead else { return }
        guard let nextStage = EvolutionStage(rawValue: pet.stage.rawValue + 1) else { return }
        guard pet.xp >= nextStage.xpRequired, pet.health > 45 else { return }
        pet.stage = nextStage
    }

    private func mood(for pet: Pet) -> PetMood {
        guard !pet.isDead else { return .dead }
        let combined = (pet.health + pet.happiness) / 2
        switch combined {
        case 90...: return .ecstatic
        case 70..<90: return .happy
        case 50..<70: return .neutral
        case 30..<50: return .sad
        case 10..<30: return .distressed
        case 1..<10: return .dying
        default: return .dead
        }
    }

    private func message(for pet: Pet, badMinutes: Double) -> String {
        if pet.isDead {
            return "\(pet.name) burned out. Build a better routine to revive the next one."
        }
        if pet.health < 15 {
            return "\(pet.name) is close to collapse. Put the phone down now."
        }
        if badMinutes >= 60 {
            return "An hour of doomscrolling hit hard. \(pet.name) needs offline time."
        }
        if badMinutes >= 30 {
            return "The scrolling is starting to show. Your pet looks uneasy."
        }
        if pet.todayOfflineSeconds >= 3_600 {
            return "\(pet.name) is thriving today. The detox is working."
        }
        return "\(pet.name) is watching your habits in real time."
    }
}
