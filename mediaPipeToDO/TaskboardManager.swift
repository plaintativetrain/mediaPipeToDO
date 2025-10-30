//
//  TaskboardManager.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import Foundation
import SwiftUI

class TaskboardManager: ObservableObject {
    @Published var taskboards: [Taskboard] = []
    @Published var currentTaskboard: Taskboard?
    @Published var showingNewTaskboardDialog = false
    @Published var showingDeleteConfirmation = false
    @Published var taskboardToDelete: Taskboard?
    @Published var showingRenameDialog = false
    @Published var taskboardToRename: Taskboard?
    @Published private(set) var metrics: TaskboardMetrics = .empty
    private let persistence: TaskboardPersistence
    private var saveWorkItem: DispatchWorkItem?
    private let saveDebounceInterval: TimeInterval = 0.4

    // Call this to manually trigger a view update (e.g., after a TodoItem changes)
    func notifyChange() {
        objectWillChange.send()
        recalculateMetrics()
        scheduleSave()
    }
    
    init(persistence: TaskboardPersistence = TaskboardPersistence()) {
        self.persistence = persistence
        // Start with empty state - no default taskboards
        loadTaskboards()
    }

    deinit {
        saveWorkItem?.cancel()
    }
    
    func createNewTaskboard() {
        showingNewTaskboardDialog = true
    }
    
    func addTaskboard(name: String) {
        let newTaskboard = Taskboard(name: name)
        taskboards.append(newTaskboard)
        currentTaskboard = newTaskboard // Always switch to the new one
        recalculateMetrics()
        scheduleSave()
    }
    
    func selectTaskboard(_ taskboard: Taskboard) {
        currentTaskboard = taskboard
    }
    
    func deleteTaskboard(_ taskboard: Taskboard) {
        taskboardToDelete = taskboard
        showingDeleteConfirmation = true
    }
    
    func confirmDeleteTaskboard(_ taskboard: Taskboard) {
        if let index = taskboards.firstIndex(where: { $0.id == taskboard.id }) {
            taskboards.remove(at: index)
            
            // If we deleted the current taskboard, select another one or set to nil
            if currentTaskboard?.id == taskboard.id {
                currentTaskboard = taskboards.first
            }
        }
        taskboardToDelete = nil
        recalculateMetrics()
        scheduleSave()
    }
    
    func renameTaskboard(_ taskboard: Taskboard) {
        taskboardToRename = taskboard
        showingRenameDialog = true
    }
    
    func updateTaskboardName(_ taskboard: Taskboard, newName: String) {
        if let index = taskboards.firstIndex(where: { $0.id == taskboard.id }) {
            taskboards[index].name = newName
            
            // Update current taskboard if it's the one being renamed
            if currentTaskboard?.id == taskboard.id {
                currentTaskboard = taskboards[index]
            }
        }
        taskboardToRename = nil
        recalculateMetrics()
        scheduleSave()
    }
    
    // Update taskboard's task lists (called by TaskListManager)
    func updateTaskboard(_ taskboard: Taskboard, with taskLists: [TaskList]) {
        if let index = taskboards.firstIndex(where: { $0.id == taskboard.id }) {
            taskboards[index].taskLists = taskLists
            
            // Update current taskboard reference
            if currentTaskboard?.id == taskboard.id {
                currentTaskboard = taskboards[index]
            }
            recalculateMetrics()
            scheduleSave()
        }
    }
    
    private func loadTaskboards() {
        let storedTaskboards = persistence.load()
        taskboards = storedTaskboards
        currentTaskboard = taskboards.first
        recalculateMetrics()
    }

    func resetAllData() {
        saveWorkItem?.cancel()
        persistence.clear()
        taskboards.removeAll()
        currentTaskboard = nil
        metrics = .empty
    }

    private func scheduleSave() {
        saveWorkItem?.cancel()

        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.persistence.save(self.taskboards)
        }

        saveWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + saveDebounceInterval, execute: workItem)
    }

    private func recalculateMetrics() {
        var totalTasks = 0
        var completedTasks = 0
        var allTasks: [TaskWithContext] = []
        var upcomingTasks: [TaskWithContext] = []
        var tasksByDay: [Date: [TaskWithContext]] = [:]
        let calendar = Calendar.current
        let now = Date()

        func collectMetrics(from todo: TodoItem, in taskboard: Taskboard, list: TaskList) {
            totalTasks += 1
            if todo.isCompleted {
                completedTasks += 1
            }

            let context = TaskWithContext(
                todoItem: todo,
                taskboard: taskboard,
                taskList: list
            )
            allTasks.append(context)

            if let dueDate = todo.dueDate {
                let startOfDueDay = calendar.startOfDay(for: dueDate)
                tasksByDay[startOfDueDay, default: []].append(context)

                if dueDate > now {
                    upcomingTasks.append(context)
                }
            }

            for subtask in todo.subtasks {
                collectMetrics(from: subtask, in: taskboard, list: list)
            }
        }

        for taskboard in taskboards {
            for taskList in taskboard.taskLists {
                for todo in taskList.todos {
                    collectMetrics(from: todo, in: taskboard, list: taskList)
                }
            }
        }

        upcomingTasks.sort { lhs, rhs in
            let lhsDate = lhs.todoItem.dueDate ?? Date.distantFuture
            let rhsDate = rhs.todoItem.dueDate ?? Date.distantFuture
            return lhsDate < rhsDate
        }

        metrics = TaskboardMetrics(
            totalTasks: totalTasks,
            completedTasks: completedTasks,
            allTasks: allTasks,
            upcomingTasks: upcomingTasks,
            tasksByDay: tasksByDay
        )
    }
}

final class TaskboardPersistence {
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let queue = DispatchQueue(label: "com.mediapipetodo.persistence", qos: .utility)
    private let defaultsKey = "SavedTaskboards"

    func load() -> [Taskboard] {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey) else {
            return []
        }

        do {
            return try decoder.decode([Taskboard].self, from: data)
        } catch {
            // Data schema likely changed; wipe persisted payload so the app can start fresh.
            UserDefaults.standard.removeObject(forKey: defaultsKey)
            #if DEBUG
            print("[TaskboardPersistence] Failed to decode saved taskboards, cleared persisted snapshot: \(error)")
            #endif
            return []
        }
    }

    func clear() {
        UserDefaults.standard.removeObject(forKey: defaultsKey)
    }

    func save(_ taskboards: [Taskboard]) {
        let snapshot = taskboards.map { self.cloneTaskboard($0) }

        queue.async { [encoder = self.encoder, defaultsKey = self.defaultsKey, snapshot] in
            do {
                let data = try encoder.encode(snapshot)
                UserDefaults.standard.set(data, forKey: defaultsKey)
            } catch {
                assertionFailure("Failed to encode taskboards: \(error)")
            }
        }
    }

    private func cloneTaskboard(_ taskboard: Taskboard) -> Taskboard {
        let clonedLists = taskboard.taskLists.map(cloneTaskList)
        return Taskboard(id: taskboard.id, name: taskboard.name, taskLists: clonedLists, createdDate: taskboard.createdDate)
    }

    private func cloneTaskList(_ taskList: TaskList) -> TaskList {
        let clonedTodos = taskList.todos.map(cloneTodoItem)
        return TaskList(id: taskList.id, name: taskList.name, createdDate: taskList.createdDate, todos: clonedTodos)
    }

    private func cloneTodoItem(_ todoItem: TodoItem) -> TodoItem {
        let clonedItem = TodoItem(
            id: todoItem.id,
            title: todoItem.title,
            description: todoItem.description,
            isCompleted: todoItem.isCompleted,
            nestable: todoItem.nestable,
            dueDate: todoItem.dueDate
        )
        clonedItem.subtasks = todoItem.subtasks.map(cloneTodoItem)
        clonedItem.isNewlyCreated = todoItem.isNewlyCreated
        return clonedItem
    }
}
