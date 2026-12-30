import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: TaskStore
    @Environment(\.scenePhase) private var scenePhase

    @State private var newTaskTitle = ""
    @State private var pinNewTask = true
    @FocusState private var isInputFocused: Bool

    private var pinnedTasks: [TaskItem] {
        store.tasks.filter { !$0.isCompleted && $0.isPinned }
    }

    private var normalTasks: [TaskItem] {
        store.tasks.filter { !$0.isCompleted && !$0.isPinned }
    }

    private var completedTasks: [TaskItem] {
        store.tasks.filter { $0.isCompleted }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                quickAddBar
                taskList
            }
            .navigationTitle("TodoLock")
            .toolbar {
                if !completedTasks.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Dọn việc xong") {
                            withAnimation {
                                store.clearCompleted()
                            }
                        }
                        .font(.subheadline)
                    }
                }
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                store.reload()
            }
        }
    }

    private var quickAddBar: some View {
        HStack(spacing: 10) {
            TextField("Thêm việc cần làm...", text: $newTaskTitle)
                .textFieldStyle(.roundedBorder)
                .focused($isInputFocused)
                .submitLabel(.done)
                .onSubmit(submitNewTask)

            Button {
                pinNewTask.toggle()
            } label: {
                Image(systemName: pinNewTask ? "pin.fill" : "pin")
                    .foregroundStyle(pinNewTask ? .orange : .secondary)
                    .frame(width: 34, height: 34)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
            }
            .accessibilityLabel("Ghim lên màn hình khóa")

            Button(action: submitNewTask) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
            }
            .disabled(newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.bar)
    }

    @ViewBuilder
    private var taskList: some View {
        if store.tasks.isEmpty {
            ContentUnavailableView(
                "Chưa có việc nào",
                systemImage: "checklist",
                description: Text("Thêm việc ở trên và ghim (📌) để hiện ngay trên màn hình khóa.")
            )
        } else {
            List {
                if !pinnedTasks.isEmpty {
                    Section("Ưu tiên trên màn hình khóa") {
                        ForEach(pinnedTasks) { task in
                            TaskRow(task: task)
                        }
                    }
                }

                if !normalTasks.isEmpty {
                    Section("Cần làm") {
                        ForEach(normalTasks) { task in
                            TaskRow(task: task)
                        }
                    }
                }

                if !completedTasks.isEmpty {
                    Section("Đã hoàn thành (\(completedTasks.count))") {
                        ForEach(completedTasks) { task in
                            TaskRow(task: task)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }

    private func submitNewTask() {
        let trimmed = newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation {
            store.addTask(title: trimmed, isPinned: pinNewTask)
        }
        newTaskTitle = ""
    }
}

private struct TaskRow: View {
    @EnvironmentObject private var store: TaskStore
    let task: TaskItem

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation {
                    store.toggleCompleted(task)
                }
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isCompleted ? .green : .accentColor)
            }
            .buttonStyle(.plain)

            Text(task.title)
                .strikethrough(task.isCompleted, color: .secondary)
                .foregroundStyle(task.isCompleted ? .secondary : .primary)
                .lineLimit(2)

            Spacer()

            if !task.isCompleted {
                Button {
                    withAnimation {
                        store.togglePinned(task)
                    }
                } label: {
                    Image(systemName: task.isPinned ? "pin.fill" : "pin")
                        .font(.subheadline)
                        .foregroundStyle(task.isPinned ? Color.orange : Color.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                withAnimation {
                    store.deleteTask(task)
                }
            } label: {
                Label("Xóa", systemImage: "trash")
            }
        }
    }
}
