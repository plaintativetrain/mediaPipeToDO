//
//  AddTodoView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

extension DateFormatter {
    static let mediumStyle: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
}

struct AddTodoView: View {
    @ObservedObject var viewModel: TodoListViewModel
    var parentTodo: TodoItem?
    
    @State private var title = ""
    @State private var description = ""
    @State private var selectedDate: Date?
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                
                Spacer()
                
                Text(parentTodo == nil ? "Add Task" : "Add Subtask")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Add") {
                    if !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        if let parentTodo = parentTodo {
                            viewModel.addSubtask(to: parentTodo, title: title, description: description, dueDate: selectedDate)
                        } else {
                            viewModel.addTodo(title: title, description: description, dueDate: selectedDate)
                        }
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .buttonStyle(.borderedProminent)
            }
            .padding()
            
            Divider()
            
            // Form content
            Form {
                Section(header: Text("Task Details")) {
                    TextField("Task Title", text: $title)
                        .textFieldStyle(.roundedBorder)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description (Optional)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        TextEditor(text: $description)
                            .frame(minHeight: 80, maxHeight: 120)
                            .padding(.top, 8)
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
                            .datePickerStyle(.graphical)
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
