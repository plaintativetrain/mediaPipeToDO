//
//  TaskboardDetailView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 08/09/25.
//

import SwiftUI

struct TaskboardDetailView: View {
    var taskboard: Taskboard
    @ObservedObject var taskboardManager: TaskboardManager
    @ObservedObject var taskListManager: TaskListManager
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(taskboard.name)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("\(taskboard.taskLists.count) list\(taskboard.taskLists.count == 1 ? "" : "s") • \(totalTasksCount) task\(totalTasksCount == 1 ? "" : "s")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        taskListManager.createNewList(in: taskboard)
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "plus")
                            Text("Add List")
                        }
                        .font(.caption)
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.yellow)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 16)
                
                // Task Lists Horizontal Scroll
                if taskboard.taskLists.isEmpty {
                    // Empty state
                    VStack(spacing: 16) {
                        Image(systemName: "tray")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No lists yet")
                            .font(.title2)
                            .foregroundColor(.gray)
                        
                        Text("Create your first list to organize your tasks")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                        
                        Button("Create List") {
                            taskListManager.createNewList(in: taskboard)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                        .tint(.yellow)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(32)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        NSApp.keyWindow?.makeFirstResponder(nil)
                    }
                } else {
                    ZStack {
                        // Background tap gesture to remove focus
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                NSApp.keyWindow?.makeFirstResponder(nil)
                            }
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(taskboard.taskLists) { taskList in
                                    TaskListCardView(
                                        taskList: taskList,
                                        taskListManager: taskListManager
                                    )
                                    .environmentObject(taskboardManager)
                                    .frame(width: 380, height: cardHeight(for: geometry))
                                }
                                
                                // Add new list card
                                addNewListCard(height: cardHeight(for: geometry))
                            }
                            .padding(.horizontal, 24)
                            .padding(.bottom, 24)
                        }
                        .frame(maxHeight: .infinity)
                    }
                }
            }
    }
    .padding(.bottom, 18)
        .background(Color(red: 0.10, green: 0.10, blue: 0.10))
        .onAppear {
            taskListManager.setCurrentTaskboard(taskboard)
        }
    }
    
    // MARK: - Helper Views
    
    private func addNewListCard(height: CGFloat) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "square.stack.3d.up")
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.6))
            
            Text("Add New List")
                .font(.headline)
                .foregroundColor(.gray)
            
            Button("Create List") {
                taskListManager.createNewList(in: taskboard)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
            .tint(.yellow)
        }
        .frame(width: 380, height: height)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.windowBackgroundColor).opacity(0.3))
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [8, 4]))
                )
        )
        .contentShape(Rectangle())
        .onTapGesture {
            taskListManager.createNewList(in: taskboard)
        }
        .padding(.bottom, 2)
    }
    
    // MARK: - Helper Functions
    
    private func cardHeight(for geometry: GeometryProxy) -> CGFloat {
        // Padding above cards (header + extra space)
        let headerHeight: CGFloat = 36
        let topPadding: CGFloat = headerHeight + 24 // header + extra
        let bottomPadding: CGFloat = 24 // enough to keep above window edge
        let cardHeight = geometry.size.height - topPadding - bottomPadding
        return cardHeight
    }
    
    private var totalTasksCount: Int {
        taskboard.taskLists.reduce(0) { total, taskList in
            total + taskList.todos.count
        }
    }
}

// MARK: - TaskListManager Extension

extension TaskListManager {
    func setCurrentTaskboard(_ taskboard: Taskboard) {
        currentTaskboard = taskboard
        taskLists = taskboard.taskLists
    }
    
    func createNewList(in taskboard: Taskboard) {
        createNewListDirectly()
    }
}
