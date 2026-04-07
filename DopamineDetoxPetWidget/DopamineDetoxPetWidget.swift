import SwiftUI
import WidgetKit

struct PetStatusEntry: TimelineEntry {
    let date: Date
    let name: String
    let speciesEmoji: String
    let moodEmoji: String
    let health: Double
    let happiness: Double
    let streakDays: Int
    let stage: String
    let statusMessage: String
}

struct PetStatusProvider: TimelineProvider {
    func placeholder(in context: Context) -> PetStatusEntry {
        PetStatusEntry(
            date: .now,
            name: "Mochi",
            speciesEmoji: "🐱",
            moodEmoji: "😊",
            health: 92,
            happiness: 88,
            streakDays: 3,
            stage: "Baby",
            statusMessage: "Offline time is winning."
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (PetStatusEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PetStatusEntry>) -> Void) {
        let entry = loadEntry()
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 15, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func loadEntry() -> PetStatusEntry {
        let defaults = UserDefaults(suiteName: SharedSettings.appGroupIdentifier)

        return PetStatusEntry(
            date: defaults?.object(forKey: SharedSettings.Key.petUpdatedAt) as? Date ?? .now,
            name: defaults?.string(forKey: SharedSettings.Key.petName) ?? "Mochi",
            speciesEmoji: defaults?.string(forKey: SharedSettings.Key.petSpeciesEmoji) ?? "🐱",
            moodEmoji: defaults?.string(forKey: SharedSettings.Key.petMoodEmoji) ?? "😐",
            health: defaults?.double(forKey: SharedSettings.Key.petHealth) ?? 100,
            happiness: defaults?.double(forKey: SharedSettings.Key.petHappiness) ?? 80,
            streakDays: defaults?.integer(forKey: SharedSettings.Key.petStreakDays) ?? 0,
            stage: defaults?.string(forKey: SharedSettings.Key.petStage) ?? "Baby",
            statusMessage: defaults?.string(forKey: SharedSettings.Key.petStatusMessage) ?? "Your pet is waiting for better habits."
        )
    }
}

struct PetStatusWidgetEntryView: View {
    let entry: PetStatusProvider.Entry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.11, green: 0.14, blue: 0.21),
                    Color(red: 0.23, green: 0.28, blue: 0.39),
                    Color(red: 0.95, green: 0.58, blue: 0.36)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.stage.uppercased())
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white.opacity(0.72))
                        Text(entry.name)
                            .font(.headline.weight(.heavy))
                            .foregroundStyle(.white)
                    }

                    Spacer()

                    HStack(spacing: 6) {
                        Text(entry.speciesEmoji)
                        Text(entry.moodEmoji)
                    }
                    .font(.title3)
                }

                metricRow(title: "Health", value: entry.health, tint: .green)
                metricRow(title: "Happy", value: entry.happiness, tint: .yellow)

                if family != .systemSmall {
                    HStack {
                        statPill(title: "Streak", value: "\(entry.streakDays)d")
                        statPill(title: "Updated", value: entry.date.formatted(date: .omitted, time: .shortened))
                    }
                }

                Text(entry.statusMessage)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.82))
                    .lineLimit(family == .systemSmall ? 2 : 3)
            }
            .padding(14)
        }
        .containerBackground(for: .widget) { }
    }

    private func metricRow(title: String, value: Double, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.74))
                Spacer()
                Text("\(Int(value.rounded()))%")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.white)
            }
            ProgressView(value: min(max(value, 0), 100), total: 100)
                .tint(tint)
        }
    }

    private func statPill(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.68))
            Text(value)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct DopamineDetoxPetWidget: Widget {
    let kind = SharedSettings.petStatusWidgetKind

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PetStatusProvider()) { entry in
            PetStatusWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Pet Health")
        .description("See your pet's current health, happiness, and streak.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemSmall) {
    DopamineDetoxPetWidget()
} timeline: {
    PetStatusEntry(
        date: .now,
        name: "Mochi",
        speciesEmoji: "🐱",
        moodEmoji: "😊",
        health: 92,
        happiness: 88,
        streakDays: 3,
        stage: "Baby",
        statusMessage: "Offline time is winning."
    )
}
