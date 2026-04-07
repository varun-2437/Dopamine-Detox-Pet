//
//  ContentView.swift
//  DopamineDetoxPet
//
//  Created by MURUGESHVARUN on 07/04/26.
//

import FamilyControls
import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]
    @Query private var configs: [AppConfig]

    @StateObject private var petEngine = PetEngine.shared
    @StateObject private var screenTimeManager = ScreenTimeManager.shared
    @State private var showActivityPicker = false

    var body: some View {
        NavigationStack {
            Group {
                if let pet = currentPet, let log = todayLog, let config = appConfig {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            heroCard(for: pet)
                            statGrid(for: pet)
                            screenTimePanel(for: pet, log: log, config: config)
                            quickActions(for: pet, log: log)
                            todaySummary(for: pet, log: log)
                            recentEvents(for: log)
                        }
                        .padding(20)
                    }
                    .background(backgroundGradient)
                } else {
                    ProgressView("Preparing your pet...")
                        .task {
                            await seedInitialDataIfNeeded()
                        }
                }
            }
            .navigationTitle("Dopamine Detox Pet")
        }
        .task {
            await seedInitialDataIfNeeded()
            screenTimeManager.refreshAuthorizationStatus()
            screenTimeManager.fetchTodayUsage()
            refreshPetState()
        }
        .familyActivityPicker(
            title: "Choose Apps to Track",
            headerText: "Pick the apps, categories, or websites that should hurt your pet when overused.",
            footerText: "These selections stay private and are stored as Screen Time tokens.",
            isPresented: $showActivityPicker,
            selection: Binding(
                get: { screenTimeManager.activitySelection },
                set: { screenTimeManager.updateSelection($0) }
            )
        )
    }

    private var currentPet: Pet? {
        pets.first(where: { !$0.isDead }) ?? pets.first
    }

    private var appConfig: AppConfig? {
        configs.first
    }

    private var todayLog: DailyLog? {
        let today = Calendar.current.startOfDay(for: .now)
        return logs.first(where: { Calendar.current.isDate($0.date, inSameDayAs: today) })
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(red: 0.08, green: 0.11, blue: 0.17),
                Color(red: 0.16, green: 0.22, blue: 0.33),
                Color(red: 0.95, green: 0.56, blue: 0.35)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private func heroCard(for pet: Pet) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(pet.stage.displayName.uppercased())
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white.opacity(0.7))
                        .tracking(2)

                    Text(pet.name)
                        .font(.largeTitle.weight(.black))
                        .foregroundStyle(.white)

                    Text("\(pet.personalityTrait) \(pet.species.rawValue.capitalized)")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.78))
                }

                Spacer()

                PetAvatarView(
                    speciesEmoji: pet.species.emoji,
                    moodEmoji: petEngine.currentMood.emoji,
                    health: pet.health
                )
            }

            VStack(alignment: .leading, spacing: 10) {
                meterRow(title: "Health", value: pet.health, tint: .green)
                meterRow(title: "Happiness", value: pet.happiness, tint: .yellow)
                meterRow(title: "Hunger", value: 100 - pet.hunger, tint: .mint)
                meterRow(title: "Evolution", value: petEngine.progressTowardNextStage(for: pet) * 100, tint: .pink)
            }

            Text(petEngine.statusMessage)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.88))
        }
        .padding(20)
        .background(.white.opacity(0.13), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        )
    }

    private func statGrid(for pet: Pet) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            statCard(title: "Screen Time", value: formattedDuration(pet.todayScreenTimeSeconds), detail: "Today")
            statCard(title: "Offline Time", value: formattedDuration(pet.todayOfflineSeconds), detail: "Today")
            statCard(title: "XP", value: "\(pet.xp)", detail: "Total progress")
            statCard(title: "Streak", value: "\(pet.streakDays) days", detail: "Clean days")
        }
    }

    private func screenTimePanel(for pet: Pet, log: DailyLog, config: AppConfig) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Screen Time Access")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                Spacer()
                Text(screenTimeManager.statusTitle)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.16), in: Capsule())
                    .foregroundStyle(.white)
            }

            Text(screenTimeManager.setupMessage)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.84))
                .lineSpacing(4)

            Text(screenTimeManager.selectedActivitySummary)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.72))

            HStack(spacing: 12) {
                statCard(
                    title: "Reported Usage",
                    value: formattedDuration(screenTimeManager.todayUsageSeconds),
                    detail: "App group snapshot"
                )
                statCard(
                    title: "Social Media",
                    value: formattedDuration(screenTimeManager.socialMediaUsageSeconds),
                    detail: "Reported by extension"
                )
            }

            HStack(spacing: 12) {
                actionButton(title: "Request Access", systemImage: "lock.shield", tint: .purple) {
                    Task {
                        await requestScreenTimeAuthorization(config: config)
                    }
                }

                actionButton(title: "Choose Apps", systemImage: "square.grid.2x2", tint: .pink) {
                    showActivityPicker = true
                }
            }

            HStack(spacing: 12) {
                actionButton(title: "Sync Snapshot", systemImage: "arrow.triangle.2.circlepath", tint: .teal) {
                    syncUsageSnapshot(into: pet, log: log)
                }

                actionButton(title: screenTimeManager.isMonitoringActive ? "Stop Monitor" : "Start Monitor", systemImage: "clock.badge", tint: .indigo) {
                    toggleMonitoring(config: config)
                }
            }

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Threshold")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.72))
                    Stepper(value: thresholdBinding(for: config), in: 5...120, step: 5) {
                        Text("\(config.monitoringThresholdMinutes) minutes")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                    }
                    .tint(.white)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(.white.opacity(0.11), in: RoundedRectangle(cornerRadius: 22, style: .continuous))

                actionButton(title: "Apply Shields", systemImage: "shield.fill", tint: .gray) {
                    screenTimeManager.applyShields()
                }
            }

            HStack(spacing: 12) {
                actionButton(title: "Clear Shields", systemImage: "xmark.shield", tint: .gray) {
                    screenTimeManager.clearShields()
                }

                statCard(
                    title: "Threshold Event",
                    value: "\(config.monitoringThresholdMinutes)m",
                    detail: "Per tracked activity"
                )
            }

            Text("On a real device: request access, choose tracked apps, set a threshold, then start monitoring. The monitor extension receives threshold callbacks and the shield extension renders the block screen.")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.65))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func quickActions(for pet: Pet, log: DailyLog) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)

            HStack(spacing: 12) {
                actionButton(title: "Scrolled 15m", systemImage: "iphone", tint: .red) {
                    petEngine.recordScrollSession(minutes: 15, pet: pet, log: log)
                    syncWidgetSnapshot(for: pet)
                    try? modelContext.save()
                }

                actionButton(title: "Stayed Offline 15m", systemImage: "leaf.fill", tint: .green) {
                    petEngine.recordOfflineSession(minutes: 15, pet: pet, log: log)
                    syncWidgetSnapshot(for: pet)
                    try? modelContext.save()
                }
            }

            HStack(spacing: 12) {
                actionButton(title: "Scrolled 30m", systemImage: "bolt.fill", tint: .orange) {
                    petEngine.recordScrollSession(minutes: 30, pet: pet, log: log)
                    syncWidgetSnapshot(for: pet)
                    try? modelContext.save()
                }

                actionButton(title: "Reset Today", systemImage: "arrow.counterclockwise", tint: .blue) {
                    petEngine.resetToday(for: pet, log: log)
                    syncWidgetSnapshot(for: pet)
                    try? modelContext.save()
                }
            }
        }
    }

    private func todaySummary(for pet: Pet, log: DailyLog) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today")
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)

            Text(summaryText(for: pet, log: log))
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.84))
                .lineSpacing(4)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.black.opacity(0.2), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func recentEvents(for log: DailyLog) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Events")
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)

            if log.eventsLog.isEmpty {
                Text("No events yet. Your next action will shape the pet.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
            } else {
                ForEach(log.eventsLog.prefix(5), id: \.self) { event in
                    Text("• \(event)")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.84))
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func meterRow(title: String, value: Double, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                Text("\(Int(value.rounded()))%")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.white)
            }

            ProgressView(value: min(max(value, 0), 100), total: 100)
                .tint(tint)
        }
    }

    private func statCard(title: String, value: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.72))
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
            Text(detail)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.66))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.white.opacity(0.11), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func actionButton(title: String, systemImage: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .background(tint.opacity(0.85), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func summaryText(for pet: Pet, log: DailyLog) -> String {
        let overLimit = max(0, pet.todayScreenTimeSeconds - pet.dailyLimit)
        if overLimit > 0 {
            return "\(pet.name) is over the daily limit by \(formattedDuration(overLimit)). Health is dropping faster than happiness can recover."
        }
        if log.offlineSeconds > log.socialMediaSeconds {
            return "Offline time is winning. \(pet.name) gained \(log.xpEarned) XP and is building toward the next evolution."
        }
        return "The day is still recoverable. A few clean offline blocks will stabilize \(pet.name)."
    }

    private func formattedDuration(_ seconds: Int) -> String {
        let hours = seconds / 3_600
        let minutes = (seconds % 3_600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    private func seedInitialDataIfNeeded() async {
        if configs.isEmpty {
            modelContext.insert(AppConfig())
        }

        if pets.isEmpty {
            modelContext.insert(Pet(name: "Mochi", species: .cat))
        }

        if todayLog == nil {
            modelContext.insert(DailyLog())
        }

        try? modelContext.save()
    }

    private func refreshPetState() {
        guard let pet = currentPet else { return }
        petEngine.refresh(pet: pet)
        syncWidgetSnapshot(for: pet)
        try? modelContext.save()
    }

    private func requestScreenTimeAuthorization(config: AppConfig) async {
        await screenTimeManager.requestAuthorization()
        config.hasGrantedScreenTimePermission = screenTimeManager.isAuthorized
        try? modelContext.save()
    }

    private func syncUsageSnapshot(into pet: Pet, log: DailyLog) {
        screenTimeManager.fetchTodayUsage()

        pet.todayScreenTimeSeconds = screenTimeManager.todayUsageSeconds
        pet.todayOfflineSeconds = max(0, 57_600 - screenTimeManager.todayUsageSeconds)

        log.totalScreenTimeSeconds = screenTimeManager.todayUsageSeconds
        log.socialMediaSeconds = screenTimeManager.socialMediaUsageSeconds
        log.offlineSeconds = pet.todayOfflineSeconds
        log.eventsLog.insert("Synced Screen Time snapshot", at: 0)

        petEngine.refresh(pet: pet)
        syncWidgetSnapshot(for: pet)
        try? modelContext.save()
    }

    private func toggleMonitoring(config: AppConfig) {
        if screenTimeManager.isMonitoringActive {
            screenTimeManager.stopMonitoring()
        } else {
            screenTimeManager.startMonitoring(thresholdMinutes: config.monitoringThresholdMinutes)
        }
        config.hasGrantedScreenTimePermission = screenTimeManager.isAuthorized
        try? modelContext.save()
    }

    private func thresholdBinding(for config: AppConfig) -> Binding<Int> {
        Binding(
            get: { config.monitoringThresholdMinutes },
            set: {
                config.monitoringThresholdMinutes = $0
                try? modelContext.save()
            }
        )
    }

    private func syncWidgetSnapshot(for pet: Pet) {
        WidgetSnapshotStore.writeSnapshot(
            for: pet,
            moodEmoji: petEngine.currentMood.emoji,
            statusMessage: petEngine.statusMessage
        )
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Pet.self, DailyLog.self, AppConfig.self], inMemory: true)
}
