//
//  NewTaskListDialog.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

struct NewTaskListDialog: View {
    let taskListManager: TaskListManager
    @State private var listName = ""
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("New Task List")
                .font(.title2)
                .fontWeight(.bold)
            
            TextField("List name", text: $listName)
                .textFieldStyle(.roundedBorder)
                .onSubmit {
                    createList()
                }
            
            HStack(spacing: 12) {
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.escape)
                
                Button("Create") {
                    createList()
                }
                .keyboardShortcut(.return)
                .disabled(listName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(24)
        .frame(width: 300)
        .onAppear {
            listName = ""
        }
    }
    
    private func createList() {
        let trimmedName = listName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedName.isEmpty {
            taskListManager.createList(named: trimmedName)
            dismiss()
        }
    }
}

#Preview {
    NewTaskListDialog(taskListManager: TaskListManager())
}
