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

    // Call this to manually trigger a view update (e.g., after a TodoItem changes)
    func notifyChange() {
        objectWillChange.send()
    }
    
    init() {
        // Start with empty state - no default taskboards
        loadTaskboards()
    }
    
    func createNewTaskboard() {
        showingNewTaskboardDialog = true
    }
    
    func addTaskboard(name: String) {
        let newTaskboard = Taskboard(name: name)
        taskboards.append(newTaskboard)
        currentTaskboard = newTaskboard // Always switch to the new one
        saveTaskboards()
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
        saveTaskboards()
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
        saveTaskboards()
    }
    
    // Update taskboard's task lists (called by TaskListManager)
    func updateTaskboard(_ taskboard: Taskboard, with taskLists: [TaskList]) {
        if let index = taskboards.firstIndex(where: { $0.id == taskboard.id }) {
            taskboards[index].taskLists = taskLists
            
            // Update current taskboard reference
            if currentTaskboard?.id == taskboard.id {
                currentTaskboard = taskboards[index]
            }
            saveTaskboards()
        }
    }
    
    private func saveTaskboards() {
        if let encoded = try? JSONEncoder().encode(taskboards) {
            UserDefaults.standard.set(encoded, forKey: "SavedTaskboards")
        }
    }
    
    private func loadTaskboards() {
        if let data = UserDefaults.standard.data(forKey: "SavedTaskboards"),
           let decoded = try? JSONDecoder().decode([Taskboard].self, from: data) {
            taskboards = decoded
            currentTaskboard = taskboards.first
        }
    }
}
