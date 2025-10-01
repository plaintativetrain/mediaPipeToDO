//
//  CalendarView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 06/09/25.
//

import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var taskboardManager: TaskboardManager
    @State private var currentDate = Date()
    @State private var selectedDate: Date?
    @State private var activePopoverDate: Date? = nil
    @State private var overflowTasks: [TaskWithContext] = []
    @State private var animationDirection: AnimationDirection = .none
    
    private let calendar = Calendar.current
    
    // Use a computed property that builds the cache without modifying state
    private var tasksCache: [String: [TaskWithContext]] {
        var cache: [String: [TaskWithContext]] = [:]
        
        for date in calendarDates {
            let dateKey = cacheKeyFormatter.string(from: date)
            var tasks: [TaskWithContext] = []
            
            for taskboard in taskboardManager.taskboards {
                for taskList in taskboard.taskLists {
                    let tasksWithDueDate = getAllTasksWithDueDate(from: taskList.todos, taskboard: taskboard, taskList: taskList)
                    let filteredTasks = tasksWithDueDate.filter { task in
                        guard let dueDate = task.todoItem.dueDate else { return false }
                        return calendar.isDate(dueDate, inSameDayAs: date)
                    }
                    tasks.append(contentsOf: filteredTasks)
                }
            }
            
            cache[dateKey] = tasks
        }
        
        return cache
    }
    
    // Formatter for cache keys - includes full date
    private let cacheKeyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    // Formatter for month/year header display
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()
    
    private let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }()
    
    enum AnimationDirection {
        case none, forward, backward
    }
    
    // Dynamic task limit based on day cell height
    private func calculateMaxTasksForHeight(_ dayHeight: CGFloat) -> Int {
        // Reserve space for date number (24pt) + padding (16pt) + spacing (8pt)
        let reservedSpace: CGFloat = 48
        let availableForTasks = max(0, dayHeight - reservedSpace)
        
        // Each task block is approximately 20pt height + 2pt spacing
        let taskHeight: CGFloat = 22
        
        let calculatedMaxTasks = Int(availableForTasks / taskHeight)
        
        // Ensure at least 1 task is always shown, even at minimum window height
        // This way there's always at least one task visible before "+N more" appears
        let maxTasks = max(1, calculatedMaxTasks)
        
        return min(maxTasks, 5) // Cap at 5 tasks maximum for readability
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Fixed header
                calendarHeader
                    .frame(height: 60)
                
                // Days of week header
                daysOfWeekHeader
                    .frame(height: 44)
                
                // Calendar grid takes remaining space
                calendarDatesSection(totalHeight: geometry.size.height)
                    .frame(maxHeight: .infinity)
            }
        }
        .padding()
    }
    
    private var calendarHeader: some View {
        HStack {
            Button(action: previousMonth) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)

            Spacer()
            
            Text(dateFormatter.string(from: currentDate))
                .font(.title)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Spacer()
            
            Button(action: nextMonth) {
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    private func calendarDatesSection(totalHeight: CGFloat) -> some View {
        let headerHeight: CGFloat = 60  // Calendar header (fixed)
        let daysHeaderHeight: CGFloat = 44  // Days of week header (fixed)
        let verticalPadding: CGFloat = 32  // Top and bottom padding from body
        let searchBarSpacer: CGFloat = 66  // Spacer in ContentView for search bar overlay
        
        // Calculate number of weeks first
        let totalDays = calendarDates.count
        let numberOfWeeks = Int(ceil(Double(totalDays) / 7.0))
        
        // Account for spacing between rows (2pt between each row)
        let rowSpacing: CGFloat = 2
        let totalRowSpacing = rowSpacing * CGFloat(numberOfWeeks - 1)
        
        // Calculate available height for the calendar grid
        let availableHeight = totalHeight - headerHeight - daysHeaderHeight - verticalPadding - searchBarSpacer - totalRowSpacing
        
        // Calculate height per day - distribute remaining space equally
        let dayHeight = max(40, availableHeight / CGFloat(numberOfWeeks))
        
        // Calculate dynamic max tasks
        let dynamicMaxTasks = calculateMaxTasksForHeight(dayHeight)
        
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 2) {
            ForEach(calendarDates, id: \.self) { date in
                CalendarDayView(
                    date: date,
                    currentDate: currentDate,
                    tasks: tasksForDate(date),
                    maxTasks: dynamicMaxTasks,
                    dayHeight: dayHeight,
                    activePopoverDate: $activePopoverDate,
                    overflowTasks: $overflowTasks,
                    onTaskTap: { task in
                        navigateToTaskboard(task.taskboard)
                    },
                    onOverflowTap: {
                        showOverflowPopup(for: date, maxTasks: dynamicMaxTasks)
                    }
                )
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.8)
                    .delay(Double.random(in: 0...0.1)),
                    value: currentDate
                )
            }
        }
        .padding(.horizontal, 16)
        .transition(
            .asymmetric(
                insertion: .move(edge: animationDirection == .forward ? .trailing : .leading)
                    .combined(with: .opacity),
                removal: .move(edge: animationDirection == .forward ? .leading : .trailing)
                    .combined(with: .opacity)
            )
        )
    }
    
    private var daysOfWeekHeader: some View {
        HStack(spacing: 0) {
            ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                Text(day)
                    .font(.system(.callout, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 24)
    }
    
    // MARK: - Calendar Logic
    
    // Computed property with memoization for calendar dates
    private var calendarDates: [Date] {
        let startOfMonth = calendar.dateInterval(of: .month, for: currentDate)?.start ?? currentDate
        let endOfMonth = calendar.dateInterval(of: .month, for: currentDate)?.end ?? currentDate
        let startOfCalendar = calendar.dateInterval(of: .weekOfYear, for: startOfMonth)?.start ?? startOfMonth
        
        // Calculate how many weeks we need
        let endOfCalendar = calendar.dateInterval(of: .weekOfYear, for: calendar.date(byAdding: .day, value: -1, to: endOfMonth) ?? endOfMonth)?.end ?? endOfMonth
        let totalDays = calendar.dateComponents([.day], from: startOfCalendar, to: endOfCalendar).day ?? 42
        
        var dates: [Date] = []
        dates.reserveCapacity(totalDays)  // Pre-allocate array capacity
        var date = startOfCalendar
        
        // Generate the calculated number of days
        for _ in 0..<totalDays {
            dates.append(date)
            date = calendar.date(byAdding: .day, value: 1, to: date) ?? date
        }
        
        return dates
    }
    
    private func previousMonth() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            animationDirection = .backward
            currentDate = calendar.date(byAdding: .month, value: -1, to: currentDate) ?? currentDate
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            animationDirection = .none
        }
    }
    
    private func nextMonth() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            animationDirection = .forward
            currentDate = calendar.date(byAdding: .month, value: 1, to: currentDate) ?? currentDate
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            animationDirection = .none
        }
    }
    
    private func tasksForDate(_ date: Date) -> [TaskWithContext] {
        // Use the cached tasks from the computed property
        let dateKey = cacheKeyFormatter.string(from: date)
        return tasksCache[dateKey] ?? []
    }
    
    private func getAllTasksWithDueDate(from todos: [TodoItem], taskboard: Taskboard, taskList: TaskList) -> [TaskWithContext] {
        var result: [TaskWithContext] = []
        
        for todo in todos {
            if todo.dueDate != nil {
                result.append(TaskWithContext(todoItem: todo, taskboard: taskboard, taskList: taskList))
            }
            // Recursively get subtasks
            result.append(contentsOf: getAllTasksWithDueDate(from: todo.subtasks, taskboard: taskboard, taskList: taskList))
        }
        
        return result
    }
    
    private func navigateToTaskboard(_ taskboard: Taskboard) {
        taskboardManager.selectTaskboard(taskboard)
    }
    

    
    private func showOverflowPopup(for date: Date, maxTasks: Int) {
        let tasks = tasksForDate(date)
        overflowTasks = Array(tasks.dropFirst(maxTasks)) // Show tasks beyond the max allowed
        activePopoverDate = date
    }
}

// MARK: - Supporting Views

struct CalendarDayView: View {
    let date: Date
    let currentDate: Date
    let tasks: [TaskWithContext]
    let maxTasks: Int
    let dayHeight: CGFloat
    @Binding var activePopoverDate: Date?
    @Binding var overflowTasks: [TaskWithContext]
    let onTaskTap: (TaskWithContext) -> Void
    let onOverflowTap: () -> Void
    
    private let calendar = Calendar.current
    private let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }()
    
    private var isCurrentMonth: Bool {
        calendar.isDate(date, equalTo: currentDate, toGranularity: .month)
    }
    
    private var isToday: Bool {
        calendar.isDateInToday(date)
    }
    
    private var displayedTasks: [TaskWithContext] {
        Array(tasks.prefix(maxTasks)) // Show max tasks based on available space
    }
    
    private var overflowCount: Int {
        max(0, tasks.count - maxTasks)
    }
    
    private var backgroundGradient: LinearGradient {
        if isToday {
            return LinearGradient(
                colors: [Color.blue.opacity(0.15), Color.blue.opacity(0.15)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else if isCurrentMonth {
            return LinearGradient(
                colors: [Color.clear, Color.clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            return LinearGradient(
                colors: [Color.clear, Color.clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Day number
            HStack {
                Text(dayFormatter.string(from: date))
                    .font(.system(.callout, design: .rounded))
                    .fontWeight(.medium)
                    .foregroundColor(isToday ? .blue : (isCurrentMonth ? .primary : .secondary))
                    .frame(width: 24, height: 24)
                
                Spacer()
            }
            
            // Task blocks
            VStack(alignment: .leading, spacing: 2) {
                ForEach(displayedTasks, id: \.todoItem.id) { task in
                    TaskBlockView(task: task) {
                        onTaskTap(task)
                    }
                }
                
                // Overflow indicator
                if overflowCount > 0 {
                    Button(action: onOverflowTap) {
                        HStack(spacing: 4) {
                            Image(systemName: "ellipsis")
                                .font(.caption2)
                            Text("\(overflowCount) more")
                                .font(.caption2)
                        }
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                    .scaleEffect(1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.8), value: overflowCount)
                    .popover(isPresented: Binding(
                        get: { activePopoverDate == date },
                        set: { if !$0 { activePopoverDate = nil } }
                    ),
                        attachmentAnchor: .point(.center),
                        arrowEdge: .bottom) {
                        OverflowPopoverView(
                            date: date,
                            tasks: overflowTasks,
                            onTaskTap: { task in
                                onTaskTap(task)
                                activePopoverDate = nil
                            }
                        )
                    }
                }
            }
            
            Spacer()
        }
        .frame(height: dayHeight)
        .padding(8)
            .background {
                if isToday {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.blue.opacity(0.15))
                } else if isCurrentMonth {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.clear)
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.1))
                }
            }
        .overlay {
            if isToday {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.blue.opacity(0.6), lineWidth: 2)
            }
        }
        .opacity(isCurrentMonth ? 1.0 : 0.4)
    }
}

struct TaskBlockView: View {
    let task: TaskWithContext
    let onTap: () -> Void
    @State private var isPressed = false
    
    private var truncatedTitle: String {
        if task.todoItem.title.count > 18 {
            return String(task.todoItem.title.prefix(15)) + "..."
        }
        return task.todoItem.title
    }
    
    private var truncatedDescription: String {
        if task.todoItem.description.count > 25 {
            return String(task.todoItem.description.prefix(22)) + "..."
        }
        return task.todoItem.description
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 2) {
                Text(truncatedTitle)
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                // Description removed for calendar task block
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.blue)
            )
            .shadow(color: .blue.opacity(0.15), radius: 1, x: 0, y: 1)
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.8), value: isPressed)
        }
        .buttonStyle(.plain)
        .onLongPressGesture(minimumDuration: 0) { } onPressingChanged: { pressing in
            isPressed = pressing
        }
    }
}

struct OverflowPopoverView: View {
    let date: Date
    let tasks: [TaskWithContext]
    let onTaskTap: (TaskWithContext) -> Void
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter
    }()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(tasks.enumerated()), id: \.element.todoItem.id) { index, task in
                TaskPopoverItemView(task: task, onTap: { onTaskTap(task) })
                
                if index < tasks.count - 1 {
                    Divider()
                        .background(Color.black.opacity(0.3))
                }
            }
        }
        .padding(.horizontal,12)
        .frame(width: 220)
        .background(.thickMaterial, in: RoundedRectangle(cornerRadius: 8))
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

struct TaskPopoverItemView: View {
    let task: TaskWithContext
    let onTap: () -> Void
    @State private var isHovered = false
    
    private var truncatedTitle: String {
        if task.todoItem.title.count > 35 {
            return String(task.todoItem.title.prefix(32)) + "..."
        }
        return task.todoItem.title
    }
    
    private var truncatedDescription: String {
        if task.todoItem.description.count > 50 {
            return String(task.todoItem.description.prefix(47)) + "..."
        }
        return task.todoItem.description
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 2) {
                Text(truncatedTitle)
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(1)
                
                if !task.todoItem.description.isEmpty {
                    Text(truncatedDescription)
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .lineLimit(1)
                }
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

// MARK: - Data Models

struct TaskWithContext {
    let todoItem: TodoItem
    let taskboard: Taskboard
    let taskList: TaskList
}

#Preview {
    CalendarView()
        .environmentObject(TaskboardManager())
}
