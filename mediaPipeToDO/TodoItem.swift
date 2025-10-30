//
//  TodoItem.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import Foundation
import SwiftUI

class TodoItem: ObservableObject, Identifiable, Codable {
    let id: UUID
    @Published var title: String
    @Published var description: String
    @Published var isCompleted: Bool
    @Published var subtasks: [TodoItem]
    @Published var nestable: Bool
    @Published var dueDate: Date?
    @Published var isNewlyCreated: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id, title, description, isCompleted, subtasks, nestable, dueDate, isNewlyCreated
    }
    
    init(id: UUID = UUID(), title: String, description: String = "", isCompleted: Bool = false, nestable: Bool = true, dueDate: Date? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.isCompleted = isCompleted
        self.subtasks = []
        self.nestable = nestable
        self.dueDate = dueDate
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        description = try container.decode(String.self, forKey: .description)
        isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
        subtasks = try container.decode([TodoItem].self, forKey: .subtasks)
        nestable = try container.decode(Bool.self, forKey: .nestable)
        dueDate = try container.decodeIfPresent(Date.self, forKey: .dueDate)
        isNewlyCreated = try container.decodeIfPresent(Bool.self, forKey: .isNewlyCreated) ?? false
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(description, forKey: .description)
        try container.encode(isCompleted, forKey: .isCompleted)
        try container.encode(subtasks, forKey: .subtasks)
        try container.encode(nestable, forKey: .nestable)
        try container.encodeIfPresent(dueDate, forKey: .dueDate)
        try container.encode(isNewlyCreated, forKey: .isNewlyCreated)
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
