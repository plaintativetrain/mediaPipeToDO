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
    
    init() {
        // Create a default list with existing data for migration
        let defaultList = TaskList(name: "My Tasks")
        taskLists.append(defaultList)
    }
    
    // MARK: - List Management
    
    func createList(named name: String) {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let newList = TaskList(name: name)
        taskLists.append(newList)
    }
    
    func createNewList() {
        showingNewListDialog = true
    }
    
    func deleteList(_ list: TaskList) {
        listToDelete = list
        showingDeleteConfirmation = true
    }
    
    func confirmDeleteList(_ list: TaskList) {
        taskLists.removeAll { $0.id == list.id }
        listToDelete = nil
        showingDeleteConfirmation = false
    }
    
    func cancelDeleteList() {
        listToDelete = nil
        showingDeleteConfirmation = false
    }
}
