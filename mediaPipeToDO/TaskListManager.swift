//
//  TaskListManager.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import Foundation
import SwiftUI

class TaskListManager: ObservableObject {
    @Published var taskLists: [TaskList] = []
    @Published var showingDeleteConfirmation = false
    @Published var showingNewListDialog = false
    @Published var listToDelete: TaskList?
    @Published var newlyCreatedListId: UUID? = nil  // Track newly created list for auto-focus
    
    private var taskboardManager: TaskboardManager?
    internal var currentTaskboard: Taskboard?
    ListManager: ObservableObject {
    @Published var taskLists: [TaskList] = []
    @Published var showingDeleteConfirmation = false
    @Published var showingNewListDialog = false
    @Published var listToDelete: TaskList?
    @Published var newlyCreatedListId: UUID? = nil  // Track newly created list for auto-focus
    
    init() {
        // Start with no lists or tasks
    }
    
    func setTaskboardManager(_ manager: TaskboardManager) {
        self.taskboardManager = manager
        updateFromCurrentTaskboard()
    }
    
    func updateFromCurrentTaskboard() {
        guard let manager = taskboardManager else { return }
        currentTaskboard = manager.currentTaskboard
        taskLists = currentTaskboard?.taskLists ?? []
    }
    
    private func syncToTaskboard() {
        guard let manager = taskboardManager,
              let taskboard = currentTaskboard else { return }
        manager.updateTaskboard(taskboard, with: taskLists)
    }
    
    // MARK: - List Management
    
    func createList(named name: String) {
        let newList = TaskList(name: name)
        taskLists.append(newList)
        newlyCreatedListId = newList.id  // Mark this list as newly created
        syncToTaskboard()
    }
    
    func createNewList() {
        showingNewListDialog = true
    }
    
    func createNewListDirectly() {
        // Create list with placeholder name and trigger edit mode
        createList(named: "New List")
    }
    
    func deleteList(_ list: TaskList) {
        listToDelete = list
        showingDeleteConfirmation = true
    }
    
    func confirmDeleteList(_ list: TaskList) {
        taskLists.removeAll { $0.id == list.id }
        listToDelete = nil
        showingDeleteConfirmation = false
        syncToTaskboard()
    }
    
    func cancelDeleteList() {
        listToDelete = nil
        showingDeleteConfirmation = false
    }
}
