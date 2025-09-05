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
    @State private var selectedDate: Date?
    @Environment(\.presentationMode) var presentationMode
    
    init(todoItem: TodoItem) {
        self.todoItem = todoItem
        self._editedTitle = State(initialValue: todoItem.title)
        self._editedDescription = State(initialValue: todoItem.description)
        self._selectedDate = State(initialValue: todoItem.dueDate)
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
                        todoItem.dueDate = selectedDate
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
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Due Date (Optional)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            if let selectedDate = selectedDate {
                                Button(action: {
                                    self.selectedDate = nil
                                }) {
                                    HStack {
                                        Image(systemName: "calendar")
                                            .foregroundColor(.blue)
                                        Text(dateDisplayText(for: selectedDate))
                                            .foregroundColor(.primary)
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.gray)
                                            .font(.caption)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(8)
                                }
                                .buttonStyle(.plain)
                            } else {
                                Button(action: {
                                    self.selectedDate = Date()
                                }) {
                                    HStack {
                                        Image(systemName: "calendar.badge.plus")
                                            .foregroundColor(.blue)
                                        Text("Set due date")
                                            .foregroundColor(.blue)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(8)
                                }
                                .buttonStyle(.plain)
                            }
                            
                            Spacer()
                        }
                        
                        if selectedDate != nil {
                            DatePicker("", selection: Binding(
                                get: { selectedDate ?? Date() },
                                set: { selectedDate = $0 }
                            ), displayedComponents: .date)
                            .datePickerStyle(CompactDatePickerStyle())
                            .padding(.top, 8)
                        }
                    }
                }
            }
            .formStyle(.grouped)
        }
        .frame(minWidth: 450, minHeight: selectedDate != nil ? 400 : 350)
    }
    
    private func dateDisplayText(for date: Date) -> String {
        let calendar = Calendar.current
        let today = Date()
        
        if calendar.isDate(date, inSameDayAs: today) {
            return "Today"
        } else {
            return DateFormatter.mediumStyle.string(from: date)
        }
    }
}
