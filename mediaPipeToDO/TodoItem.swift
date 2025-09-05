//
//  TodoItem.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import Foundation

class TodoItem: ObservableObject, Identifiable {
    let id = UUID()
    @Published var title: String
    @Published var description: String
    @Published var isCompleted: Bool
    @Published var subtasks: [TodoItem]
    @Published var nestable: Bool
    
    init(title: String, description: String = "", isCompleted: Bool = false, nestable: Bool = true) {
        self.title = title
        self.description = description
        self.isCompleted = isCompleted
        self.subtasks = []
        self.nestable = nestable
    }
    
    func addSubtask(_ subtask: TodoItem) {
        subtask.nestable = false  // Subtasks cannot have their own subtasks
        subtasks.append(subtask)
    }
    
    func removeSubtask(at index: Int) {
        guard index < subtasks.count else { return }
        subtasks.remove(at: index)
    }
    
    func toggleCompletion() {
        isCompleted.toggle()
        
        if isCompleted {
            // If parent is completed, mark all subtasks as completed
            markAllSubtasksCompleted(true)
        } else {
            // If parent is uncompleted, mark all subtasks as uncompleted
            markAllSubtasksCompleted(false)
        }
    }
    
    func toggleCompletionWithParentUpdate(parentItems: [TodoItem]) {
        isCompleted.toggle()
        
        if isCompleted {
            // If this task is completed, mark all subtasks as completed
            markAllSubtasksCompleted(true)
            // Check if all siblings are completed to update parent
            updateParentCompletion(parentItems: parentItems)
        } else {
            // If this task is uncompleted, mark all subtasks as uncompleted
            markAllSubtasksCompleted(false)
            // Uncheck parent if this task is uncompleted
            updateParentCompletion(parentItems: parentItems)
        }
    }
    
    private func markAllSubtasksCompleted(_ completed: Bool) {
        for subtask in subtasks {
            subtask.isCompleted = completed
            subtask.markAllSubtasksCompleted(completed)
        }
    }
    
    private func updateParentCompletion(parentItems: [TodoItem]) {
        // Find parent and update its completion status
        for parentItem in parentItems {
            if parentItem.subtasks.contains(where: { $0.id == self.id }) {
                let allSubtasksCompleted = parentItem.subtasks.allSatisfy { $0.isCompleted }
                parentItem.isCompleted = allSubtasksCompleted
                break
            } else {
                // Recursively check nested subtasks
                updateParentCompletionRecursive(in: parentItem, parentItems: parentItems)
            }
        }
    }
    
    private func updateParentCompletionRecursive(in parent: TodoItem, parentItems: [TodoItem]) {
        for subtask in parent.subtasks {
            if subtask.subtasks.contains(where: { $0.id == self.id }) {
                let allSubtasksCompleted = subtask.subtasks.allSatisfy { $0.isCompleted }
                subtask.isCompleted = allSubtasksCompleted
                return
            } else {
                updateParentCompletionRecursive(in: subtask, parentItems: parentItems)
            }
        }
    }
}
