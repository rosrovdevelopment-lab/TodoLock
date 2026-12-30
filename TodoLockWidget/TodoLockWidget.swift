import SwiftUI
import WidgetKit
import AppIntents

struct TodoEntry: TimelineEntry {
    let date: Date
    let tasks: [TaskItem]
    let totalCount: Int
    let completedCount: Int
}

struct TodoTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodoEntry {
        TodoEntry(
            date: Date(),
            tasks: [
                TaskItem(title: "Gửi báo cáo tuần", isPinned: true),
                TaskItem(title: "Mua đồ ăn tối", isPinned: true),
                TaskItem(title: "Tập thể dục 20 phút")
            ],
            totalCount: 4,
            completedCount: 1
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (TodoEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodoEntry>) -> Void) {
        let entry = makeEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func makeEntry() -> TodoEntry {
        let all = TaskStore.loadTasks()
        let active = TaskStore.prioritizedIncompleteTasks(from: all)
        let done = all.filter { $0.isCompleted }.count
        return TodoEntry(
            date: Date(),
            tasks: active,
            totalCount: all.count,
            completedCount: done
        )
    }
}

struct TodoLockWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: TodoEntry

    var body: some View {
        switch family {
        case .accessoryRectangular:
            lockScreenRectangular
        case .accessoryInline:
            lockScreenInline
        case .accessoryCircular:
            lockScreenCircular
        default:
            homeScreenSmall
        }
    }

    // MARK: - Lock Screen Rectangular (Chính: hiện 3 việc + bấm tick trực tiếp)
    private var lockScreenRectangular: some View {
        VStack(alignment: .leading, spacing: 3) {
            if entry.tasks.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                    Text("Xong hết việc rồi!")
                        .font(.headline)
                }
                Text("Mở TodoLock để thêm việc mới")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(entry.tasks.prefix(3)) { task in
                    Button(intent: ToggleTaskIntent(taskID: task.id)) {
                        HStack(spacing: 5) {
                            Image(systemName: task.isPinned ? "pin.circle" : "circle")
                                .font(.caption)
                            Text(task.title)
                                .font(.caption)
                                .fontWeight(task.isPinned ? .semibold : .regular)
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    // MARK: - Lock Screen Inline (1 dòng trên đồng hồ)
    private var lockScreenInline: some View {
        Group {
            if let top = entry.tasks.first {
                Label("\(top.title) (\(entry.tasks.count))", systemImage: "checklist")
            } else {
                Label("Hết việc cần làm", systemImage: "checkmark.circle")
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    // MARK: - Lock Screen Circular (Vòng tròn tiến độ)
    private var lockScreenCircular: some View {
        let total = max(entry.totalCount, 1)
        return Gauge(value: Double(entry.completedCount), in: 0...Double(total)) {
            Image(systemName: "checklist")
        } currentValueLabel: {
            Text("\(entry.tasks.count)")
                .font(.headline)
        }
        .gaugeStyle(.accessoryCircular)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    // MARK: - Home Screen Small
    private var homeScreenSmall: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("TodoLock")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(entry.tasks.count) việc")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            if entry.tasks.isEmpty {
                Spacer()
                VStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.green)
                    Text("Xong hết rồi!")
                        .font(.caption.bold())
                }
                .frame(maxWidth: .infinity)
                Spacer()
            } else {
                ForEach(entry.tasks.prefix(4)) { task in
                    Button(intent: ToggleTaskIntent(taskID: task.id)) {
                        HStack(spacing: 6) {
                            Image(systemName: "circle")
                                .font(.caption)
                                .foregroundStyle(task.isPinned ? .orange : .accentColor)
                            Text(task.title)
                                .font(.caption)
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0)
            }
        }
        .containerBackground(.background, for: .widget)
    }
}

struct TodoLockWidget: Widget {
    let kind = "TodoLockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TodoTimelineProvider()) { entry in
            TodoLockWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("TodoLock")
        .description("Xem và tick hoàn thành việc cần làm ngay trên màn hình khóa.")
        .supportedFamilies([
            .accessoryRectangular,
            .accessoryInline,
            .accessoryCircular,
            .systemSmall
        ])
    }
}

@main
struct TodoLockWidgetBundle: WidgetBundle {
    var body: some Widget {
        TodoLockWidget()
    }
}
