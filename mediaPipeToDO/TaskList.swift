//
//  TaskList.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import Foundation

class TaskList: ObservableObject, Identifiable, Codable, Equatable {
    let id: UUID
    @Published var name: String
    @Published var todos: [TodoItem] = []
    @Published var createdDate: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, todos, createdDate
    }
    
    init(id: UUID = UUID(), name: String, createdDate: Date = Date(), todos: [TodoItem] = []) {
        self.id = id
        self.name = name
        self.createdDate = createdDate
        self.todos = todos
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        todos = try container.decode([TodoItem].self, forKey: .todos)
        createdDate = try container.decode(Date.self, forKey: .createdDate)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(todos, forKey: .todos)
        try container.encode(createdDate, forKey: .createdDate)
    }
    
    // MARK: - Todo Management (migrated from TodoListViewModel)
    
    func addTodo(title: String, description: String = "", dueDate: Date? = nil) {
        let newTodo = TodoItem(title: title, description: description, dueDate: dueDate)
        todos.append(newTodo)
    }
    
    func addBlankTodo() {
        let newTodo = TodoItem(title: "", description: "")
        newTodo.isNewlyCreated = true
        todos.append(newTodo)
    }
    
    func removeEmptyTodo(_ todoToRemove: TodoItem) {
        // Only remove if both title and description are empty
        if todoToRemove.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && 
           todoToRemove.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            removeTodo(todoToRemove)
        }
    }
    
    func addSubtask(to parentTodo: TodoItem, title: String, description: String = "", dueDate: Date? = nil) {
        let subtask = TodoItem(title: title, description: description, dueDate: dueDate)
        parentTodo.addSubtask(subtask)
    }
    
    func removeTodo(at index: Int) {
        guard index < todos.count else { return }
        todos.remove(at: index)
    }
    
    func removeTodo(_ todoToRemove: TodoItem) {
        todos.removeAll { $0.id == todoToRemove.id }
        // Also check if it's a subtask and remove from parent
        for todo in todos {
            removeSubtask(todoToRemove, from: todo)
        }
    }
    
    func removeSubtask(_ subtaskToRemove: TodoItem) {
        for todo in todos {
            removeSubtask(subtaskToRemove, from: todo)
        }
    }
    
    private func removeSubtask(_ subtaskToRemove: TodoItem, from parentTodo: TodoItem) {
        parentTodo.subtasks.removeAll { $0.id == subtaskToRemove.id }
        // Recursively check subtasks
        for subtask in parentTodo.subtasks {
            removeSubtask(subtaskToRemove, from: subtask)
        }
    }
    
    func removeCompletedTodos() {
        todos.removeAll { $0.isCompleted }
        // Also remove completed subtasks
        for todo in todos {
            removeCompletedSubtasks(from: todo)
        }
    }
    
    private func removeCompletedSubtasks(from todo: TodoItem) {
        todo.subtasks.removeAll { $0.isCompleted }
        // Recursively remove from remaining subtasks
        for subtask in todo.subtasks {
            removeCompletedSubtasks(from: subtask)
        }
    }
    
    // MARK: - Equatable
    static func == (lhs: TaskList, rhs: TaskList) -> Bool {
        return lhs.id == rhs.id
    }
}
