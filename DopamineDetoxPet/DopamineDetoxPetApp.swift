//
//  DopamineDetoxPetApp.swift
//  DopamineDetoxPet
//
//  Created by MURUGESHVARUN on 07/04/26.
//

import SwiftUI
import SwiftData

@main
struct DopamineDetoxPetApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Pet.self,
            DailyLog.self,
            AppConfig.self,
        ])
        let persistentConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        let inMemoryConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)

        do {
            return try ModelContainer(for: schema, configurations: [persistentConfiguration])
        } catch {
            assertionFailure("Falling back to in-memory store after SwiftData failed to open the persistent store: \(error)")

            do {
                return try ModelContainer(for: schema, configurations: [inMemoryConfiguration])
            } catch {
                fatalError("Could not create any ModelContainer: \(error)")
            }
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
