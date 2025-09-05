//
//  EditTodoView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

struct EditTodoView: View {
    @ObservedObject var todoItem: TodoItem
    
    @State private var editedTitle: String
    @State private var editedDescription: String
    @Environment(\.presentationMode) var presentationMode
    
    init(todoItem: TodoItem) {
        self.todoItem = todoItem
        self._editedTitle = State(initialValue: todoItem.title)
        self._editedDescription = State(initialValue: todoItem.description)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                
                Spacer()
                
                Text("Edit Task")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Save") {
                    if !editedTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        todoItem.title = editedTitle
                        todoItem.description = editedDescription
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .disabled(editedTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .buttonStyle(.borderedProminent)
            }
            .padding()
            
            Divider()
            
            // Form content
            Form {
                Section(header: Text("Task Details")) {
                    TextField("Task Title", text: $editedTitle)
                        .textFieldStyle(.roundedBorder)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description (Optional)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        TextEditor(text: $editedDescription)
                            .frame(minHeight: 80, maxHeight: 120)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                    }
                }
            }
            .formStyle(.grouped)
        }
        .frame(minWidth: 400, minHeight: 300)
    }
}
