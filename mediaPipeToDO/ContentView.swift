//
//  ContentView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var taskListManager = TaskListManager()
    @State private var isHoveringAddArea = false
    
    var body: some View {
        ZStack {
            // Darker translucent background
            Color.black.opacity(0.3)
                .background(.thickMaterial, in: RoundedRectangle(cornerRadius: 0))
                .onTapGesture {
                    // Remove focus from any field when tapping empty space
                    hideKeyboard()
                }
            
            VStack {
                // Header
                HStack {
                    Text("Task Lists")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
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
                    .onTapGesture {
                        hideKeyboard()
                    }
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
                Text("Are you sure you want to delete \"\(listToDelete.name)\"? This action cannot be undone.")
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
