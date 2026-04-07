import Foundation
import SwiftData

@Model
final class Pet {
    var id: UUID
    var name: String
    var species: PetSpecies
    var stage: EvolutionStage
    var health: Double
    var happiness: Double
    var hunger: Double
    var xp: Int
    var streakDays: Int
    var lastFedAt: Date
    var createdAt: Date
    var isDead: Bool
    var personalityTrait: String
    var todayScreenTimeSeconds: Int
    var todayOfflineSeconds: Int
    var dailyLimit: Int

    init(name: String, species: PetSpecies) {
        self.id = UUID()
        self.name = name
        self.species = species
        self.stage = .egg
        self.health = 100
        self.happiness = 80
        self.hunger = 20
        self.xp = 0
        self.streakDays = 0
        self.lastFedAt = .now
        self.createdAt = .now
        self.isDead = false
        self.personalityTrait = ["Anxious", "Chill", "Hungry", "Wise"].randomElement() ?? "Chill"
        self.todayScreenTimeSeconds = 0
        self.todayOfflineSeconds = 0
        self.dailyLimit = 7_200
    }
}

enum PetSpecies: String, Codable, CaseIterable {
    case cat
    case dog
    case bunny
    case dragon

    var emoji: String {
        switch self {
        case .cat: return "🐱"
        case .dog: return "🐶"
        case .bunny: return "🐰"
        case .dragon: return "🐲"
        }
    }
}

enum EvolutionStage: Int, Codable, Comparable, CaseIterable {
    case egg = 0
    case baby = 1
    case teen = 2
    case adult = 3
    case ancient = 4

    static func < (lhs: EvolutionStage, rhs: EvolutionStage) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var xpRequired: Int {
        switch self {
        case .egg: return 0
        case .baby: return 50
        case .teen: return 200
        case .adult: return 600
        case .ancient: return 2_000
        }
    }

    var displayName: String {
        switch self {
        case .egg: return "Egg"
        case .baby: return "Baby"
        case .teen: return "Teen"
        case .adult: return "Adult"
        case .ancient: return "Ancient"
        }
    }
}
