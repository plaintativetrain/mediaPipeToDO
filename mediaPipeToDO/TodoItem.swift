//
//  TodoItem.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import Foundation
import SwiftUI

class TodoItem: ObservableObject, Identifiable {
    let id = UUID()
    @Published var title: String
    @Published var description: String
    @Published var isCompleted: Bool
    @Published var subtasks: [TodoItem]
    @Published var nestable: Bool
    @Published var dueDate: Date?
    
    init(title: String, description: String = "", isCompleted: Bool = false, nestable: Bool = true, dueDate: Date? = nil) {
        self.title = title
        self.description = description
        self.isCompleted = isCompleted
        self.subtasks = []
        self.nestable = nestable
        self.dueDate = dueDate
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

extension TodoItem {
    func dateDisplayText() -> (text: String, color: Color)? {
        guard let dueDate = dueDate else { return nil }
        
        let calendar = Calendar.current
        let today = Date()
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? today
        
        // Check if the date is today
        if calendar.isDate(dueDate, inSameDayAs: today) {
            return ("Today", .blue)
        }
        
        // Check if the date is tomorrow
        if calendar.isDate(dueDate, inSameDayAs: tomorrow) {
            return ("Tomorrow", .blue)
        }
        
        // Check if the date has passed
        if dueDate < today && !calendar.isDate(dueDate, inSameDayAs: today) {
            let daysPassed = calendar.dateComponents([.day], from: dueDate, to: today).day ?? 0
            return ("\(daysPassed) days ago", .red)
        }
        
        // Show the actual date
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return (formatter.string(from: dueDate), .blue)
    }
}
