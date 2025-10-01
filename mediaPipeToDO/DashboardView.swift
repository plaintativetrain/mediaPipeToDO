//
//  DashboardView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 07/09/25.
//

import SwiftUI

// Cached date formatter for better performance (shared across all instances)
private let cachedRelativeDateFormatter: RelativeDateTimeFormatter = {
    let formatter = RelativeDateTimeFormatter()
    formatter.unitsStyle = .abbreviated
    return formatter
}()

// Free function for relative date formatting, accessible to all views in this file
private func formatRelativeDate(_ date: Date) -> String {
    return cachedRelativeDateFormatter.localizedString(for: date, relativeTo: Date())
}

struct DashboardView: View {
    @EnvironmentObject var taskboardManager: TaskboardManager
    @StateObject private var pomodoroTimer = PomodoroTimer()
    @Binding var selectedSidebarItem: ContentView.SidebarItem?
    @ObservedObject var taskListManager: TaskListManager
    @AppStorage("selectedFocusTaskListId") private var selectedFocusTaskListId: String = ""
    @State private var showingTaskListPicker = false
    
    private let tileSpacing: CGFloat = 16
    private let tileCornerRadius: CGFloat = 12
    
    var body: some View {
        GeometryReader { geometry in
            let availableHeight = max(0, geometry.size.height - (2 * tileSpacing)) // Account for top/bottom padding
            let columnTileHeight = max(100, (availableHeight - (2 * tileSpacing)) / 3) // 3 tiles with 2 spacing gaps, minimum 100pt
            
            HStack(spacing: tileSpacing) {
                // Column 1: Session + Progress + Quick Access
                VStack(spacing: tileSpacing) {
                    sessionTile(height: columnTileHeight)
                    progressTile(height: columnTileHeight)
                    quickAccessTile(height: columnTileHeight)
                }
                .frame(maxWidth: .infinity)
                
                // Column 2: Focus Tile
                VStack {
                    focusTile(height: availableHeight)
                }
                .frame(maxWidth: .infinity)
                
                // Column 3: Future Tasks Tile
                VStack {
                    futureTasksTile(height: availableHeight)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(tileSpacing)
        }
        
    }
    
    // MARK: - Session Tile
    private func sessionTile(height: CGFloat) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Session")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Image(systemName: "timer")
                    .foregroundColor(.green)
            }
            
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .trim(from: 0, to: pomodoroTimer.progress)
                        .stroke(Color.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.3), value: pomodoroTimer.progress)
                    
                    VStack(spacing: 2) {
                        Text(pomodoroTimer.timeDisplayString)
                            .font(.system(.title3, design: .monospaced))
                            .fontWeight(.bold)
                        
                        Text(pomodoroTimer.currentPhase.rawValue)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                HStack(spacing: 8) {
                    Button(action: pomodoroTimer.toggleTimer) {
                        Image(systemName: pomodoroTimer.isRunning ? "pause.fill" : "play.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
                            .background(Color.green, in: Circle())
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: pomodoroTimer.resetTimer) {
                        Image(systemName: "arrow.clockwise")
                            .font(.title3)
                            .foregroundColor(.green)
                            .frame(width: 32, height: 32)
                            .background(Color.green.opacity(0.15), in: Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(16)
        .frame(height: height)
        .background(.thickMaterial, in: RoundedRectangle(cornerRadius: tileCornerRadius))
    }
    
    // MARK: - Focus Tile
    private func focusTile(height: CGFloat) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Focus")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Image(systemName: "target")
                    .foregroundColor(.green)
            }
            
            if let focusTaskList = selectedFocusTaskList {
                // Show selected task list
                constrainedTaskListView(focusTaskList)
            } else if let currentTaskboard = taskboardManager.currentTaskboard,
                      let firstTaskList = currentTaskboard.taskLists.first {
                // Show first task list from current taskboard
                constrainedTaskListView(firstTaskList)
            } else {
                // Show "Add Tasklist" button
                VStack(spacing: 16) {
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 24))
                        .foregroundColor(.gray.opacity(0.6))
                    
                    Text("No tasks to focus on")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button("Add Tasklist") {
                        showingTaskListPicker = true
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                    .tint(.green)
                }
                .frame(maxHeight: .infinity)
            }
        }
        .padding(16)
        .frame(height: height)
        .background(.thickMaterial, in: RoundedRectangle(cornerRadius: tileCornerRadius))
        .popover(isPresented: $showingTaskListPicker) {
            taskListPickerView
        }
    }
    
    private func constrainedTaskListView(_ taskList: TaskList) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(taskList.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Spacer()
                
                Button("Change") {
                    showingTaskListPicker = true
                }
                .font(.caption)
                .foregroundColor(.green)
            }
            
            ScrollView {
                LazyVStack(spacing: 6) {
                    ForEach(Array(taskList.todos.prefix(10))) { todo in
                        TaskRowView(
                            todoItem: todo,
                            taskboardName: getTaskboardName(for: taskList) ?? "Unknown",
                            navigateToTaskboard: { 
                                if let taskboard = getTaskboard(for: taskList) {
                                    navigateToTaskboard(taskboard.id)
                                }
                            },
                            taskboardManager: taskboardManager
                        )
                    }
                    
                    if taskList.todos.count > 10 {
                        Text("+\(taskList.todos.count - 10) more tasks...")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }
    
    private var taskListPickerView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Select Focus List")
                .font(.headline)
                .fontWeight(.bold)
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 12)
            
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(taskboardManager.taskboards) { taskboard in
                        ForEach(taskboard.taskLists) { taskList in
                            VStack(spacing: 0) {
                                Button(action: {
                                    selectedFocusTaskListId = taskList.id.uuidString
                                    showingTaskListPicker = false
                                }) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(taskList.name)
                                                .font(.body)
                                                .foregroundColor(.primary)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                            
                                            Text(taskboard.name)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        
                                        Spacer()
                                        
                                        Text("\(taskList.todos.count)")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .fill(Color.secondary.opacity(0.1))
                                            )
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                }
                                .buttonStyle(.plain)
                                
                                Divider()
                                    .padding(.horizontal, 16)
                            }
                        }
                    }
                }
            }
        }
        .frame(width: 300, height: 400)
    }
    
    // MARK: - Quick Access Tile
    private func quickAccessTile(height: CGFloat) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Quick Access")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Image(systemName: "bolt.fill")
                    .foregroundColor(.green)
            }

            HStack(spacing: 16) {
                quickAccessButton("New Board", icon: "square.stack.3d.up", action: taskboardManager.createNewTaskboard)
                quickAccessButton("Calendar", icon: "calendar", action: { selectedSidebarItem = .calendar })
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(16)
        .frame(height: height)
        .background(.thickMaterial, in: RoundedRectangle(cornerRadius: tileCornerRadius))
    }
    
    private func quickAccessButton(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.green)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.primary.opacity(0.05))
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Progress Tile
    private func progressTile(height: CGFloat) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Progress")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Image(systemName: "chart.pie.fill")
                    .foregroundColor(.green)
            }
            
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .trim(from: 0, to: overallProgress)
                        .stroke(Color.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.5), value: overallProgress)
                    
                    VStack(spacing: 2) {
                        Text("\(Int(overallProgress * 100))%")
                            .font(.title3)
                            .fontWeight(.bold)
                        
                        Text("Complete")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                VStack(spacing: 4) {
                    Text("\(completedTasks) of \(totalTasks) tasks")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if totalTasks > 0 {
                        Text("across \(taskboardManager.taskboards.count) board\(taskboardManager.taskboards.count == 1 ? "" : "s")")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(16)
        .frame(height: height)
        .background(.thickMaterial, in: RoundedRectangle(cornerRadius: tileCornerRadius))
    }
    
    // MARK: - Future Tasks Tile

    private func futureTasksTile(height: CGFloat) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Upcoming tasks")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Image(systemName: "clock.badge.checkmark")
                    .foregroundColor(.green)
            }
            
            if upcomingTasks.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 24))
                        .foregroundColor(.gray.opacity(0.6))
                    
                    Text("No tasks")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(Array(upcomingTasks.prefix(10)), id: \ .todoItem.id) { taskWithContext in
                            TaskRowView(
                                todoItem: taskWithContext.todoItem,
                                taskboardName: taskWithContext.taskboard.name,
                                navigateToTaskboard: { navigateToTaskboard(taskWithContext.taskboard.id) },
                                taskboardManager: taskboardManager
                            )
                        }
                        if upcomingTasks.count > 10 {
                            Text("+\(upcomingTasks.count - 10) more tasks...")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .padding(.top, 4)
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(height: height)
        .background(.thickMaterial, in: RoundedRectangle(cornerRadius: tileCornerRadius))
    }
    

    // Dedicated TaskRowView for instant feedback
    struct TaskRowView: View {
        @ObservedObject var todoItem: TodoItem
        var taskboardName: String
        var navigateToTaskboard: () -> Void
        var taskboardManager: TaskboardManager

        var body: some View {
            Button(action: navigateToTaskboard) {
                HStack(spacing: 8) {
                    Button(action: {
                        todoItem.isCompleted.toggle()
                        taskboardManager.notifyChange() // Trigger update for progress tile
                    }) {
                        Image(systemName: todoItem.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(todoItem.isCompleted ? .green : .gray)
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(todoItem.title)
                            .font(.caption)
                            .strikethrough(todoItem.isCompleted)
                            .foregroundColor(todoItem.isCompleted ? .secondary : .primary)
                            .lineLimit(1)

                        if let dueDate = todoItem.dueDate {
                            if Calendar.current.isDateInToday(dueDate) {
                                Text("Today")
                                    .font(.caption2)
                                    .foregroundColor(.orange)
                                    .fontWeight(.medium)
                            } else if Calendar.current.isDateInTomorrow(dueDate) {
                                Text("Tomorrow")
                                    .font(.caption2)
                                    .foregroundColor(.blue)
                            } else {
                                Text(formatRelativeDate(dueDate))
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }

                    Spacer()

                    Text(taskboardName)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.secondary.opacity(0.1))
                        )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.primary.opacity(0.05))
            )
        }
    }
    
    // MARK: - Computed Properties
    
    private var selectedFocusTaskList: TaskList? {
        guard !selectedFocusTaskListId.isEmpty else { return nil }
        
        for taskboard in taskboardManager.taskboards {
            for taskList in taskboard.taskLists {
                if taskList.id.uuidString == selectedFocusTaskListId {
                    return taskList
                }
            }
        }
        return nil
    }
    
    private var totalTasks: Int {
        taskboardManager.taskboards.reduce(0) { total, taskboard in
            total + taskboard.taskLists.reduce(0) { listTotal, taskList in
                listTotal + taskList.todos.count
            }
        }
    }
    
    private var completedTasks: Int {
        taskboardManager.taskboards.reduce(0) { total, taskboard in
            total + taskboard.taskLists.reduce(0) { listTotal, taskList in
                listTotal + taskList.todos.filter { $0.isCompleted }.count
            }
        }
    }
    
    private var overallProgress: Double {
        guard totalTasks > 0 else { return 0.0 }
        return Double(completedTasks) / Double(totalTasks)
    }
    
    private var futureTasks: [TaskWithContext] {
        let now = Date()
        var tasks: [TaskWithContext] = []
        
        for taskboard in taskboardManager.taskboards {
            for taskList in taskboard.taskLists {
                for todo in taskList.todos {
                    if let dueDate = todo.dueDate, dueDate > now {
                        tasks.append(TaskWithContext(
                            todoItem: todo,
                            taskboard: taskboard,
                            taskList: taskList
                        ))
                    }
                }
            }
        }
        
        return tasks.sorted { ($0.todoItem.dueDate ?? Date.distantFuture) < ($1.todoItem.dueDate ?? Date.distantFuture) }
    }
    
    private var allTasks: [TaskWithContext] {
        var tasks: [TaskWithContext] = []
        
        for taskboard in taskboardManager.taskboards {
            for taskList in taskboard.taskLists {
                for todo in taskList.todos {
                    tasks.append(TaskWithContext(
                        todoItem: todo,
                        taskboard: taskboard,
                        taskList: taskList
                    ))
                }
            }
        }
        
        // Sort by due date (today first, then future, then no due date)
        return tasks.sorted { lhs, rhs in
            switch (lhs.todoItem.dueDate, rhs.todoItem.dueDate) {
            case (nil, nil):
                return false  // Both have no due date, maintain order
            case (nil, _):
                return false  // lhs has no due date, put it after rhs
            case (_, nil):
                return true   // rhs has no due date, put lhs before rhs
            case let (lhsDate?, rhsDate?):
                let todayStart = Calendar.current.startOfDay(for: Date())
                let lhsIsToday = Calendar.current.isDate(lhsDate, inSameDayAs: todayStart)
                let rhsIsToday = Calendar.current.isDate(rhsDate, inSameDayAs: todayStart)
                
                if lhsIsToday && !rhsIsToday {
                    return true   // Today's tasks come first
                } else if !lhsIsToday && rhsIsToday {
                    return false  // Today's tasks come first
                } else {
                    return lhsDate < rhsDate  // Sort by date
                }
            }
        }
    }
    
    private var upcomingTasks: [TaskWithContext] {
        let todayStart = Calendar.current.startOfDay(for: Date())
        
        return allTasks.filter { taskWithContext in
            guard let dueDate = taskWithContext.todoItem.dueDate else {
                return false // Exclude tasks with no due date
            }
            // Include tasks that are due today or later
            return dueDate >= todayStart
        }
    }
    

// Move this outside DashboardView so TaskRowView can access it

    
    private func navigateToTaskboard(_ taskboardId: UUID) {
        // Find the taskboard and set it as current
        if let taskboard = taskboardManager.taskboards.first(where: { $0.id == taskboardId }) {
            taskboardManager.currentTaskboard = taskboard
            // Trigger navigation to taskboard view - this would typically be handled
            // by the parent view or navigation coordinator
        }
    }
    
    private func getTaskboard(for taskList: TaskList) -> Taskboard? {
        return taskboardManager.taskboards.first { taskboard in
            taskboard.taskLists.contains { $0.id == taskList.id }
        }
    }
    
    private func getTaskboardName(for taskList: TaskList) -> String? {
        return getTaskboard(for: taskList)?.name
    }
    
    private func createNewTask() {
        // Create a new task in the first available task list of the current taskboard
        guard let currentTaskboard = taskboardManager.currentTaskboard,
              let firstTaskList = currentTaskboard.taskLists.first else {
            // If no taskboard or task list available, create a new taskboard first
            taskboardManager.createNewTaskboard()
            return
        }
        
        let newTask = TodoItem(title: "New Task")
        firstTaskList.todos.append(newTask)
        
        // Sync changes back to taskboard manager
        taskListManager.updateFromCurrentTaskboard()
    }
}

class PomodoroTimer: ObservableObject {
    @Published var isRunning = false
    @Published var timeRemaining: TimeInterval = 25 * 60 // 25 minutes
    @Published var currentPhase: TimerPhase = .work
    
    private var timer: Timer?
    private let workDuration: TimeInterval = 25 * 60
    private let shortBreakDuration: TimeInterval = 5 * 60
    private let longBreakDuration: TimeInterval = 15 * 60
    
    enum TimerPhase: String, CaseIterable {
        case work = "Work"
        case shortBreak = "Short Break"
        case longBreak = "Long Break"
    }
    
    var progress: Double {
        let totalTime: TimeInterval
        switch currentPhase {
        case .work:
            totalTime = workDuration
        case .shortBreak:
            totalTime = shortBreakDuration
        case .longBreak:
            totalTime = longBreakDuration
        }
        return 1.0 - (timeRemaining / totalTime)
    }
    
    var timeDisplayString: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    func toggleTimer() {
        if isRunning {
            pauseTimer()
        } else {
            startTimer()
        }
    }
    
    private func startTimer() {
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.timeRemaining -= 1
            
            if self.timeRemaining <= 0 {
                self.timerCompleted()
            }
        }
    }
    
    private func pauseTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    
    func resetTimer() {
        pauseTimer()
        switch currentPhase {
        case .work:
            timeRemaining = workDuration
        case .shortBreak:
            timeRemaining = shortBreakDuration
        case .longBreak:
            timeRemaining = longBreakDuration
        }
    }
    
    private func timerCompleted() {
        pauseTimer()
        
        // Move to next phase
        switch currentPhase {
        case .work:
            currentPhase = .shortBreak
            timeRemaining = shortBreakDuration
        case .shortBreak:
            currentPhase = .work
            timeRemaining = workDuration
        case .longBreak:
            currentPhase = .work
            timeRemaining = workDuration
        }
    }
}

#Preview {
    DashboardView(
        selectedSidebarItem: .constant(.dashboard),
        taskListManager: TaskListManager()
    )
    .environmentObject(TaskboardManager())
}
