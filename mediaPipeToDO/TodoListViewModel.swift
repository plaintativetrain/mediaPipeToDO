//
//  TodoListViewModel.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import Foundation

class TodoListViewModel: ObservableObject {
    @Published var todos: [TodoItem] = []
    
    func addTodo(title: String, description: String = "", dueDate: Date? = nil) {
        let newTodo = TodoItem(title: title, description: description, dueDate: dueDate)
        todos.append(newTodo)
    }
    
    func addBlankTodo() {
        let newTodo = TodoItem(title: "", description: "")
        todos.append(newTodo)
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
    
    func removeEmptyTodo(_ todoToRemove: TodoItem) {
        // Only remove if both title and description are empty
        if todoToRemove.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && 
           todoToRemove.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            removeTodo(todoToRemove)
        }
    }
    
    private func removeCompletedSubtasks(from todo: TodoItem) {
        todo.subtasks.removeAll { $0.isCompleted }
        // Recursively remove completed subtasks from remaining subtasks
        for subtask in todo.subtasks {
            removeCompletedSubtasks(from: subtask)
        }
    }
}
