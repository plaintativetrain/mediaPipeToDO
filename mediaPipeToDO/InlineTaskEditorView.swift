//
//  InlineTaskEditorView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

struct InlineTaskEditorView: View {
    @EnvironmentObject var taskboardManager: TaskboardManager
    @ObservedObject var todoItem: TodoItem
    @ObservedObject var viewModel: TodoListViewModel
    let isSubtask: Bool
    @State private var isEditingTitle = false
    @State private var isEditingDescription = false
    @State private var showDatePicker = false
    @State private var tempTitle: String = ""
    @State private var tempDescription: String = ""
    @State private var selectedDate: Date = Date()
    @FocusState private var titleFocused: Bool
    @FocusState private var descriptionFocused: Bool
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            // Simple vertical line for subtasks
            if isSubtask {
                Rectangle()
                    .fill(Color.gray.opacity(0.4))
                    .frame(width: 2)
                    .padding(.leading, 8)
                    .padding(.trailing, 12)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                Button(action: {
                    todoItem.toggleCompletionWithParentUpdate(parentItems: viewModel.todos)
                    markDirty()
                }) {
                    Image(systemName: todoItem.isCompleted ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(todoItem.isCompleted ? .green : .gray)
                        .font(.title2)
                }
                .buttonStyle(.plain)
                
                VStack(alignment: .leading, spacing: 4) {
                    // Title editing
                    if isEditingTitle || todoItem.title.isEmpty {
                        TextField("Task title", text: $tempTitle)
                            .font(.headline)
                            .textFieldStyle(.plain)
                            .focused($titleFocused)
                            .onKeyPress(.tab) {
                                // Tab pressed - move to description
                                if !tempTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    commitTitleEdit()
                                    startDescriptionEdit()
                                } else {
                                    commitTitleEdit()
                                }
                                return .handled
                            }
                            .onSubmit {
                                // Enter pressed - just commit
                                commitTitleEdit()
                            }
                            .onAppear {
                                tempTitle = todoItem.title
                                if todoItem.title.isEmpty || todoItem.isNewlyCreated {
                                    isEditingTitle = true
                                    // Delay focus to ensure view is fully loaded and avoid search bar interference
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        titleFocused = true
                                        todoItem.isNewlyCreated = false
                                    }
                                }
                            }
                    } else {
                        Button(action: {
                            startTitleEdit()
                        }) {
                            Text(todoItem.title)
                                .font(.headline)
                                .strikethrough(todoItem.isCompleted)
                                .foregroundColor(todoItem.isCompleted ? .gray : .primary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    // Description editing - show if has description OR currently editing this specific task
                    if !todoItem.description.isEmpty {
                        // Always show description if it exists
                        if isEditingDescription {
                            TextField("Add description", text: $tempDescription)
                                .font(.caption)
                                .textFieldStyle(.plain)
                                .focused($descriptionFocused)
                                .onKeyPress(.tab) {
                                    // Tab pressed - open date picker
                                    commitDescriptionEdit()
                                    showDatePicker = true
                                    return .handled
                                }
                                .onSubmit {
                                    // Enter pressed - just commit
                                    commitDescriptionEdit()
                                }
                                .onAppear {
                                    tempDescription = todoItem.description
                                }
                        } else {
                            Button(action: {
                                startDescriptionEdit()
                            }) {
                                Text(todoItem.description)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(.plain)
                        }
                    } else if isEditingTitle || isEditingDescription {
                        // Only show "Add description" when actively editing this task
                        if isEditingDescription {
                            TextField("Add description", text: $tempDescription)
                                .font(.caption)
                                .textFieldStyle(.plain)
                                .focused($descriptionFocused)
                                .onKeyPress(.tab) {
                                    // Tab pressed - open date picker
                                    commitDescriptionEdit()
                                    showDatePicker = true
                                    return .handled
                                }
                                .onSubmit {
                                    // Enter pressed - just commit
                                    commitDescriptionEdit()
                                }
                                .onAppear {
                                    tempDescription = todoItem.description
                                }
                        } else {
                            Button(action: {
                                startDescriptionEdit()
                            }) {
                                Text("Add description")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    // Date section
                    HStack(spacing: 12) {
                        if let dateResult = todoItem.dateDisplayText(), !dateResult.text.isEmpty {
                            Button(action: {
                                showDatePicker.toggle()
                            }) {
                                Text(dateResult.text)
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(dateResult.color)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(dateResult.color.opacity(0.1))
                                    )
                            }
                            .buttonStyle(.plain)
                        } else {
                            Button(action: {
                                showDatePicker.toggle()
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "calendar")
                                    Text("Add Date")
                                }
                                .font(.caption)
                                .foregroundColor(.blue)
                            }
                            .buttonStyle(.plain)
                        }
                        
                        Spacer()
                    }
                }
                
                Spacer()
                
                HStack(spacing: 8) {
                    if todoItem.nestable {
                        Button(action: {
                            addSubtask()
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                                .font(.title2)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Button(action: {
                        showingDeleteConfirmation = true
                    }) {
                        Image(systemName: "trash.circle.fill")
                            .foregroundColor(.red)
                            .font(.title2)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            // Subtasks
            if !todoItem.subtasks.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(todoItem.subtasks) { subtask in
                        InlineTaskEditorView(todoItem: subtask, viewModel: viewModel, isSubtask: true)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.windowBackgroundColor).opacity(0.7))
                                    .background(.thickMaterial, in: RoundedRectangle(cornerRadius: 16))
                            )
                    }
                }
                .padding(.top, 4)
            }
            }
        }
        .padding(.vertical, 4)
        .popover(isPresented: $showDatePicker) {
            VStack(spacing: 16) {
                Text("Set Due Date")
                    .font(.headline)
                
                DatePicker("Due Date", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .labelsHidden()
                    .onAppear {
                        selectedDate = todoItem.dueDate ?? Date()
                    }
                
                HStack(spacing: 12) {
                    if todoItem.dueDate != nil {
                        Button("Remove Date") {
                            todoItem.dueDate = nil
                            showDatePicker = false
                            markDirty()
                        }
                        .foregroundColor(.red)
                    }
                    
                    Button("Cancel") {
                        showDatePicker = false
                    }
                    
                    Button("Set Date") {
                        todoItem.dueDate = selectedDate
                        showDatePicker = false
                        markDirty()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .frame(width: 300, height: 220)
        }
        .onChange(of: titleFocused) { _, focused in
            if !focused && isEditingTitle {
                commitTitleEdit()
            }
        }
        .onChange(of: descriptionFocused) { _, focused in
            if !focused && isEditingDescription {
                commitDescriptionEdit()
            }
        }
        .alert("Delete Task", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteTask()
            }
        } message: {
            Text("Are you sure you want to delete this task? This will also delete all subtasks and cannot be undone.")
        }
    }
    
    private func startTitleEdit() {
        tempTitle = todoItem.title
        isEditingTitle = true
        titleFocused = true
    }
    
    private func commitTitleEdit() {
        let trimmedTitle = tempTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedTitle.isEmpty {
            // Check if task should be removed for being empty
            if let adapter = viewModel as? TaskListViewModelAdapter {
                adapter.removeEmptyTodo(todoItem)
                markDirty()
            } else {
                // Fallback for original TodoListViewModel
                deleteTask()
            }
        } else {
            if todoItem.title != trimmedTitle {
                todoItem.title = trimmedTitle
                markDirty()
            }
            isEditingTitle = false
        }
    }
    
    private func startDescriptionEdit() {
        tempDescription = todoItem.description
        isEditingDescription = true
        descriptionFocused = true
    }
    
    private func commitDescriptionEdit() {
        let newDescription = tempDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        if todoItem.description != newDescription {
            todoItem.description = newDescription
            markDirty()
        }
        isEditingDescription = false
    }
    
    private func addSubtask() {
        let newSubtask = TodoItem(title: "", description: "", nestable: false)
        todoItem.addSubtask(newSubtask)
        markDirty()
    }
    
    private func deleteTask() {
        if let parentIndex = viewModel.todos.firstIndex(where: { $0.id == todoItem.id }) {
            viewModel.removeTodo(at: parentIndex)
        } else {
            // Handle subtask deletion by finding parent
            viewModel.removeSubtask(todoItem)
        }
        markDirty()
    }

    private func markDirty() {
        taskboardManager.notifyChange()
    }
}
