import WidgetKit
import SwiftUI

private let appGroupId = "group.com.aungkokonaing.habitTracker.HabitWidget"
private let openAppURL = URL(string: "habitTracker://home")!

struct HabitItem: Identifiable {
    let id = UUID()
    let name: String
    let emoji: String
    let completed: Bool
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> HabitEntry {
        HabitEntry(date: Date(), completed: 0, total: 0, habits: [])
    }

    func getSnapshot(in context: Context, completion: @escaping (HabitEntry) -> ()) {
        let entry = HabitEntry(
            date: Date(),
            completed: 2,
            total: 5,
            habits: [
                HabitItem(name: "Exercise", emoji: "🏃", completed: true),
                HabitItem(name: "Read", emoji: "📖", completed: true),
                HabitItem(name: "Meditate", emoji: "🧘", completed: false),
            ]
        )
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HabitEntry>) -> ()) {
        let userDefaults = UserDefaults(suiteName: appGroupId)
        let completed = userDefaults?.integer(forKey: "completed") ?? 0
        let total = userDefaults?.integer(forKey: "total") ?? 0
        let habits = parseHabitList(userDefaults?.string(forKey: "habitList"))

        let entry = HabitEntry(
            date: Date(),
            completed: completed,
            total: total,
            habits: habits
        )
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }

    private func parseHabitList(_ json: String?) -> [HabitItem] {
        guard let data = json?.data(using: .utf8),
              let array = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return []
        }
        return array.compactMap { dict -> HabitItem? in
            guard let name = dict["name"] as? String else { return nil }
            let emoji = (dict["emoji"] as? String) ?? ""
            let completed = (dict["completed"] as? Bool) ?? false
            return HabitItem(name: name, emoji: emoji, completed: completed)
        }
    }
}

struct HabitEntry: TimelineEntry {
    let date: Date
    let completed: Int
    let total: Int
    let habits: [HabitItem]
}

struct HabitWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: HabitEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

struct SmallWidgetView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today's Progress")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            Spacer(minLength: 0)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(entry.completed)")
                    .font(.system(size: 36, weight: .bold))
                Text("/")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Text("\(entry.total)")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Text("habits")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .widgetURL(openAppURL)
    }
}

struct MediumWidgetView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Today's Habits")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer(minLength: 0)
                Text("\(entry.completed)/\(entry.total)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            if entry.habits.isEmpty {
                Text("No habits for today")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer(minLength: 0)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(entry.habits.prefix(5)) { habit in
                        HStack(spacing: 8) {
                            Image(systemName: habit.completed ? "checkmark.circle.fill" : "circle")
                                .font(.body)
                                .foregroundColor(habit.completed ? .green : .secondary)
                            if !habit.emoji.isEmpty {
                                Text(habit.emoji)
                                    .font(.body)
                            }
                            Text(habit.name)
                                .font(.caption)
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                    }
                }
            }
        }
        .padding()
        .widgetURL(openAppURL)
    }
}

struct HabitWidget: Widget {
    let kind: String = "HabitWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                HabitWidgetEntryView(entry: entry)
                    .containerBackground(for: .widget) {
                        Color(.systemBackground)
                    }
            } else {
                HabitWidgetEntryView(entry: entry)
            }
        }
        .configurationDisplayName("Habit Progress")
        .description("Track your daily habit progress.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
