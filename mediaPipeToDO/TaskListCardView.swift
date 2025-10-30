//
//  TaskListCardView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

struct TaskListCardView: View {
    @EnvironmentObject var taskboardManager: TaskboardManager
    @ObservedObject var taskList: TaskList
    @ObservedObject var taskListManager: TaskListManager
    @State private var isHoveringAddArea = false
    @State private var isEditingListName = false
    @State private var tempListName = ""
    @FocusState private var isNameFieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(alignment: .top) {
                if isEditingListName {
                    TextField("New List", text: $tempListName, axis: .vertical)
                        .font(.title2)
                        .fontWeight(.bold)
                        .textFieldStyle(.plain)
                        .lineLimit(1...10)
                        .focused($isNameFieldFocused)
                        .onSubmit {
                            saveListName()
                        }
                        .onAppear {
                            isNameFieldFocused = true
                        }
                        .onChange(of: isNameFieldFocused) { _, isFocused in
                            if !isFocused {
                                saveListName()
                            }
                        }
                } else {
                    Text(taskList.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            enterEditMode()
                        }
                }
                
                Spacer()
                
                // Task count
                if !taskList.todos.isEmpty {
                    Text("\(taskList.todos.count)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.thickMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
                
                if !taskList.todos.isEmpty {
                    Button("Clear Completed") {
                        withAnimation {
                            taskList.removeCompletedTodos()
                        }
                        taskboardManager.notifyChange()
                    }
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                }
                
                Button(action: {
                    withAnimation {
                        taskList.addBlankTodo()
                    }
                    taskboardManager.notifyChange()
                }) {
                        Image(systemName: "plus")
                            .font(.title2)
                            .foregroundColor(.yellow)
                }
                .buttonStyle(.plain)
                
                Button(action: {
                    withAnimation {
                        taskListManager.deleteList(taskList)
                    }
                }) {
                        Image(systemName: "trash")
                            .font(.title2)
                            .foregroundColor(.red)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 8)
            
            Divider()
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            
            // Content Area
            if taskList.todos.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 40))
                        .foregroundColor(.gray.opacity(0.5))
                    
                    Text("No tasks yet")
                        .font(.title3)
                        .foregroundColor(.gray)
                    
                    Text("Hover below to add your first task")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(32)
                .contentShape(Rectangle())
                .onTapGesture {
                    NSApp.keyWindow?.makeFirstResponder(nil)
                }
            } else {
                ScrollView {
                    ZStack(alignment: .top) {
                        // Background for tap gesture to remove focus
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                NSApp.keyWindow?.makeFirstResponder(nil)
                            }
                        
                        LazyVStack(spacing: 8) {
                            ForEach(taskList.todos) { todo in
                                InlineTaskEditorView(todoItem: todo, viewModel: TaskListViewModelAdapter(taskList: taskList), isSubtask: false)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                        .fill(Color(.windowBackgroundColor).opacity(0.7))
                                        .background(.thickMaterial, in: RoundedRectangle(cornerRadius: 16))
                                )
                            }
                            
                            // Add hover-sensitive "add a task" button area
                            Button(action: {
                                taskList.addBlankTodo()
                                taskboardManager.notifyChange()
                            }) {
                                HStack {
                                    HStack(spacing: 6) {
                                        Image(systemName: "plus.circle.fill")
                                            .foregroundColor(.yellow)
                                            .font(.title3)
                                        Text("Add a Task")
                                            .foregroundColor(.yellow)
                                            .font(.body)
                                    }
                                    .opacity(isHoveringAddArea ? 1.0 : 0.0)
                                    .animation(.easeInOut(duration: 0.2), value: isHoveringAddArea)
                                    Spacer()
                                }
                            }
                            .buttonStyle(.plain)
                            .frame(height: 40)
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                            .onHover { hovering in
                                isHoveringAddArea = hovering
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    }
                }
            }
        }
        .frame(width: 380)
        .background(.thickMaterial, in: RoundedRectangle(cornerRadius: 12))
        .onAppear {
            // Check if this list was just created
            if taskListManager.newlyCreatedListId == taskList.id {
                enterEditMode()
                taskListManager.newlyCreatedListId = nil  // Clear the flag
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func enterEditMode() {
        tempListName = taskList.name
        isEditingListName = true
    }
    
    private func saveListName() {
        let trimmedName = tempListName.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedName.isEmpty {
            // Use "New List" as default if nothing entered
            taskList.name = "New List"
        } else {
            taskList.name = trimmedName
        }
        isEditingListName = false
        taskboardManager.notifyChange()
    }
}

// Adapter to make TaskList compatible with existing InlineTaskEditorView
class TaskListViewModelAdapter: TodoListViewModel {
    private let taskList: TaskList
    
    init(taskList: TaskList) {
        self.taskList = taskList
        super.init()
    }
    
    override var todos: [TodoItem] {
        get { taskList.todos }
        set { taskList.todos = newValue }
    }
    
    override func addTodo(title: String, description: String = "", dueDate: Date? = nil) {
        taskList.addTodo(title: title, description: description, dueDate: dueDate)
    }
    
    override func addBlankTodo() {
        taskList.addBlankTodo()
    }
    
    override func addSubtask(to parentTodo: TodoItem, title: String, description: String = "", dueDate: Date? = nil) {
        taskList.addSubtask(to: parentTodo, title: title, description: description, dueDate: dueDate)
    }
    
    override func removeTodo(at index: Int) {
        taskList.removeTodo(at: index)
    }
    
    override func removeTodo(_ todoToRemove: TodoItem) {
        taskList.removeTodo(todoToRemove)
    }
    
    override func removeSubtask(_ subtaskToRemove: TodoItem) {
        taskList.removeSubtask(subtaskToRemove)
    }
    
    override func removeCompletedTodos() {
        taskList.removeCompletedTodos()
    }
    
    override func removeEmptyTodo(_ todoToRemove: TodoItem) {
        taskList.removeEmptyTodo(todoToRemove)
    }
}
