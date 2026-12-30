import AppIntents
import WidgetKit

struct ToggleTaskIntent: AppIntent {
    static var title: LocalizedStringResource = "Đánh dấu hoàn thành"
    static var description = IntentDescription("Tick hoàn thành công việc trực tiếp từ màn hình khóa.")

    @Parameter(title: "Task ID")
    var taskID: String

    init() {
        self.taskID = ""
    }

    init(taskID: UUID) {
        self.taskID = taskID.uuidString
    }

    func perform() async throws -> some IntentResult {
        if let uuid = UUID(uuidString: taskID) {
            TaskStore.toggleTask(id: uuid)
            WidgetCenter.shared.reloadAllTimelines()
        }
        return .result()
    }
}
