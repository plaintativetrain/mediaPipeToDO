//
//  ContentView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var taskboardManager = TaskboardManager()
    @StateObject private var taskListManager = TaskListManager()
    @State private var isHoveringAddArea = false
    @State private var columnVisibility = NavigationSplitViewVisibility.all
    
    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            sidebarView
        } detail: {
            mainContentView
        }
        .navigationSplitViewStyle(.balanced)
        .onAppear {
            taskListManager.setTaskboardManager(taskboardManager)
        }
        .onChange(of: taskboardManager.currentTaskboard) { _ in
            taskListManager.updateFromCurrentTaskboard()
        }
        .sheet(isPresented: $taskboardManager.showingNewTaskboardDialog) {
            NewTaskboardDialog(taskboardManager: taskboardManager)
        }
        .sheet(isPresented: $taskboardManager.showingRenameDialog) {
            RenameTaskboardDialog(taskboardManager: taskboardManager)
        }
        .alert("Delete Taskboard", isPresented: $taskboardManager.showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                if let taskboardToDelete = taskboardManager.taskboardToDelete {
                    taskboardManager.confirmDeleteTaskboard(taskboardToDelete)
                }
            }
        } message: {
            if let taskboardToDelete = taskboardManager.taskboardToDelete {
                Text("Are you sure you want to delete \"\(taskboardToDelete.name)\"? This will permanently delete all lists and tasks in this taskboard.")
            }
        }
    }
    
    private var sidebarView: some View {
    VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Taskboards")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                Spacer()
                Button(action: {
                    taskboardManager.createNewTaskboard()
                }) {
                    Image(systemName: "plus")
                        .font(.title3)
                        .foregroundColor(.yellow)
                }
                .buttonStyle(.plain)
                .help("Create New Taskboard")
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 12)
            
            if taskboardManager.taskboards.isEmpty {
                // Empty state
                VStack(spacing: 12) {
                    Image(systemName: "square.stack.3d.up")
                        .font(.system(size: 40))
                        .foregroundColor(.gray.opacity(0.6))
                    
                    Text("No taskboards yet")
                        .font(.body)
                        .foregroundColor(.gray)
                    
                    Text("Create your first taskboard to get started")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                    
                    Button("Create Taskboard") {
                        taskboardManager.createNewTaskboard()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                    .foregroundColor(.yellow)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 40)
            } else {
                // Taskboard list
                ScrollView {
                    LazyVStack(spacing: 4) {
                        ForEach(taskboardManager.taskboards) { taskboard in
                            taskboardRow(taskboard)
                        }
                    }
                    .padding(.horizontal, 8)
                }
            }
            
            Spacer()
        }
    .frame(minWidth: 220, maxWidth: 500, maxHeight: .infinity)
    }
    
    private func taskboardRow(_ taskboard: Taskboard) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(taskboard.name)
                            .font(.body)
                            .fontWeight(taskboardManager.currentTaskboard?.id == taskboard.id ? .medium : .regular)
                            .foregroundColor(.primary)
                            .lineLimit(1)
                    }
                    Spacer()
                    Menu {
                        Button("Rename") {
                            taskboardManager.renameTaskboard(taskboard)
                        }
                        Divider()
                        Button("Delete", role: .destructive) {
                            taskboardManager.deleteTaskboard(taskboard)
                        }
                    } label: {
                        ZStack {
                            Color.clear
                                .frame(width: 24, height: 24)
                                .contentShape(Rectangle())
                            Image(systemName: "ellipsis")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    .opacity(taskboardManager.currentTaskboard?.id == taskboard.id ? 1.0 : 0.6)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    taskboardManager.currentTaskboard?.id == taskboard.id ?
                    AnyView(RoundedRectangle(cornerRadius: 8).fill(Color.yellow.opacity(0.15))) :
                    AnyView(Color.clear)
                )
                .overlay(
                    taskboardManager.currentTaskboard?.id == taskboard.id ?
                    RoundedRectangle(cornerRadius: 8).stroke(Color.yellow.opacity(0.3), lineWidth: 1) : nil
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    taskboardManager.selectTaskboard(taskboard)
                }
            }
        }
    }
    
    private var mainContentView: some View {
        ZStack {
            // Darker translucent background
            Color.black.opacity(0.3)
                .background(.thickMaterial, in: RoundedRectangle(cornerRadius: 0))
                .onTapGesture {
                    // Remove focus from any field when tapping empty space
                    hideKeyboard()
                }
            
            if taskboardManager.currentTaskboard == nil {
                // No taskboard selected
                VStack(spacing: 20) {
                    Image(systemName: "square.stack.3d.up")
                        .font(.system(size: 60))
                        .foregroundColor(.gray.opacity(0.5))
                    
                    Text("No taskboard selected")
                        .font(.title2)
                        .foregroundColor(.gray)
                    
                    Text("Select a taskboard from the sidebar or create a new one")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(32)
            } else {
                VStack {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(taskboardManager.currentTaskboard?.name ?? "Task Lists")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            if let taskboard = taskboardManager.currentTaskboard {
                                Text("Taskboard")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        
                        Spacer()
                        
                        Text("\(taskListManager.taskLists.count) list\(taskListManager.taskLists.count == 1 ? "" : "s")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.thickMaterial, in: RoundedRectangle(cornerRadius: 12))
                        
                        Button(action: {
                            taskListManager.createNewList()
                        }) {
                            Image(systemName: "plus")
                                .font(.title2)
                                .foregroundColor(.primary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    
                    if taskListManager.taskLists.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "folder.badge.plus")
                                .font(.system(size: 60))
                                .foregroundColor(.gray.opacity(0.5))
                            
                            Text("No task lists yet")
                                .font(.title2)
                                .foregroundColor(.gray)
                            
                            Text("Tap the + button to create your first list")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(32)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(taskListManager.taskLists) { taskList in
                                    TaskListCardView(taskList: taskList, taskListManager: taskListManager)
                                }
                                
                                // Add new list card
                                Button(action: {
                                    taskListManager.createNewList()
                                }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "plus.circle")
                                            .foregroundColor(.yellow)
                                            .font(.title2)
                                        Text("Add New List")
                                            .foregroundColor(.primary)
                                            .font(.body)
                                            .fontWeight(.medium)
                                    }
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color(.windowBackgroundColor).opacity(0.2))
                                    )
                                }
                                .buttonStyle(.plain)
                                .onHover { hovering in
                                    isHoveringAddArea = hovering
                                }
                            }
                            .padding(.horizontal)
                        }
                        .background(
                            Color.clear
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    hideKeyboard()
                                }
                        )
                    }
                }
            }
        }
        .frame(minWidth: 1000, minHeight: 600)
        .sheet(isPresented: $taskListManager.showingNewListDialog) {
            NewTaskListDialog(taskListManager: taskListManager)
        }
        .alert("Delete List", isPresented: $taskListManager.showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                if let listToDelete = taskListManager.listToDelete {
                    taskListManager.confirmDeleteList(listToDelete)
                }
            }
        } message: {
            if let listToDelete = taskListManager.listToDelete {
                Text("Are you sure you want to delete \"\(listToDelete.name)\"? This will delete all the tasks, and this action cannot be undone.")
            }
        }
    }
    
    private func hideKeyboard() {
        NSApp.keyWindow?.makeFirstResponder(nil)
    }
}

#Preview {
    ContentView()
}
