import Foundation
import WidgetKit

enum AppGroup {
    static let defaultID = "group.com.todolock.app"

    /// SideStore/AltStore tự động đổi App Group ID khi ký bằng Apple ID miễn phí
    /// và ghi ID mới vào key `ALTAppGroups` trong Info.plist.
    static var identifier: String {
        if let groups = Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String],
           let first = groups.first, !first.isEmpty {
            return first
        }
        return defaultID
    }

    static var userDefaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }
}

final class TaskStore: ObservableObject {
    static let storageKey = "todolock.tasks.v1"

    @Published var tasks: [TaskItem] = []

    init() {
        reload()
    }

    func reload() {
        tasks = Self.loadTasks()
    }

    func addTask(title: String, isPinned: Bool = false) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let item = TaskItem(title: trimmed, isPinned: isPinned)
        tasks.insert(item, at: 0)
        persist()
    }

    func toggleCompleted(_ task: TaskItem) {
        guard let idx = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[idx].isCompleted.toggle()
        persist()
    }

    func togglePinned(_ task: TaskItem) {
        guard let idx = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[idx].isPinned.toggle()
        persist()
    }

    func deleteTask(_ task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
        persist()
    }

    func clearCompleted() {
        tasks.removeAll { $0.isCompleted }
        persist()
    }

    private func persist() {
        Self.saveTasks(tasks)
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Static Helpers (dùng chung cho App và Widget)

    static func loadTasks() -> [TaskItem] {
        guard let data = AppGroup.userDefaults.data(forKey: storageKey) else {
            return []
        }
        return (try? JSONDecoder().decode([TaskItem].self, from: data)) ?? []
    }

    static func saveTasks(_ tasks: [TaskItem]) {
        if let data = try? JSONEncoder().encode(tasks) {
            AppGroup.userDefaults.set(data, forKey: storageKey)
        }
    }

    static func toggleTask(id: UUID) {
        var current = loadTasks()
        guard let idx = current.firstIndex(where: { $0.id == id }) else { return }
        current[idx].isCompleted.toggle()
        saveTasks(current)
    }

    static func prioritizedIncompleteTasks(from tasks: [TaskItem]) -> [TaskItem] {
        tasks
            .filter { !$0.isCompleted }
            .sorted { lhs, rhs in
                if lhs.isPinned != rhs.isPinned {
                    return lhs.isPinned && !rhs.isPinned
                }
                return lhs.createdAt < rhs.createdAt
            }
    }
}
