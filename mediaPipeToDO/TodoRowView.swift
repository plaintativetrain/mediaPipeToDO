//
//  TodoRowView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

struct TodoRowView: View {
    @ObservedObject var todoItem: TodoItem
    @ObservedObject var viewModel: TodoListViewModel
    @State private var showingAddSubtask = false
    @State private var showingEditTodo = false
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button(action: {
                    todoItem.toggleCompletionWithParentUpdate(parentItems: viewModel.todos)
                }) {
                    Image(systemName: todoItem.isCompleted ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(todoItem.isCompleted ? .green : .gray)
                        .font(.title2)
                }
                .buttonStyle(.plain)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(todoItem.title)
                        .font(.headline)
                        .strikethrough(todoItem.isCompleted)
                        .foregroundColor(todoItem.isCompleted ? .gray : .primary)
                    
                    if !todoItem.description.isEmpty {
                        Text(todoItem.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .strikethrough(todoItem.isCompleted)
                    }
                    
                    if let dateResult = todoItem.dateDisplayText(), !dateResult.text.isEmpty {
                        Button(action: {
                            showingEditTodo = true
                        }) {
                            Text(dateResult.text)
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(dateResult.color)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(dateResult.color.opacity(0.1))
                                .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                Spacer()
                
                HStack(spacing: 12) {
                    if todoItem.nestable {
                        Button(action: {
                            showingAddSubtask = true
                        }) {
                            Image(systemName: "plus.circle")
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Button(action: {
                        showingEditTodo = true
                    }) {
                        Image(systemName: "pencil")
                            .foregroundColor(.orange)
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: {
                        showingDeleteConfirmation = true
                    }) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            // Subtasks
            if !todoItem.subtasks.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(todoItem.subtasks) { subtask in
                        HStack {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 2, height: 20)
                            
                            TodoRowView(todoItem: subtask, viewModel: viewModel)
                        }
                        .padding(.leading, 20)
                    }
                }
            }
        }
        .padding(.vertical, 4)
        .sheet(isPresented: $showingAddSubtask) {
            AddTodoView(viewModel: viewModel, parentTodo: todoItem)
        }
        .sheet(isPresented: $showingEditTodo) {
            EditTodoView(todoItem: todoItem)
        }
        .alert("Delete Task", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                viewModel.removeTodo(todoItem)
            }
        } message: {
            Text("Are you sure you want to delete '\(todoItem.title)'? This action cannot be undone.")
        }
    }
}
