//
//  NewTaskboardDialog.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

struct NewTaskboardDialog: View {
    @ObservedObject var taskboardManager: TaskboardManager
    @State private var taskboardName = ""
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Create New Taskboard")
                .font(.headline)
                .padding(.top)
            
            TextField("Taskboard name", text: $taskboardName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onSubmit {
                    createTaskboard()
                }
            
            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.escape)
                
                Spacer()
                
                Button("Create") {
                    createTaskboard()
                }
                .disabled(taskboardName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .keyboardShortcut(.return)
            }
        }
        .padding()
        .frame(width: 300)
        .onAppear {
            taskboardName = ""
        }
    }
    
    private func createTaskboard() {
        let trimmedName = taskboardName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedName.isEmpty {
            taskboardManager.addTaskboard(name: trimmedName)
            dismiss()
        }
    }
}

struct RenameTaskboardDialog: View {
    @ObservedObject var taskboardManager: TaskboardManager
    @State private var taskboardName = ""
    @Environment(\.dismiss) private var dismiss
    
    var taskboard: Taskboard? {
        taskboardManager.taskboardToRename
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Rename Taskboard")
                .font(.headline)
                .padding(.top)
            
            TextField("Taskboard name", text: $taskboardName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onSubmit {
                    renameTaskboard()
                }
            
            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.escape)
                
                Spacer()
                
                Button("Rename") {
                    renameTaskboard()
                }
                .disabled(taskboardName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .keyboardShortcut(.return)
            }
        }
        .padding()
        .frame(width: 300)
        .onAppear {
            taskboardName = taskboard?.name ?? ""
        }
    }
    
    private func renameTaskboard() {
        let trimmedName = taskboardName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedName.isEmpty, let taskboard = taskboard {
            taskboardManager.updateTaskboardName(taskboard, newName: trimmedName)
            dismiss()
        }
    }
}
