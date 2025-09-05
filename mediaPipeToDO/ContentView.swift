//
//  ContentView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = TodoListViewModel()
    @State private var showingAddTodo = false
    
    var body: some View {
        VStack {
            if viewModel.todos.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 60))
                        .foregroundColor(.gray.opacity(0.5))
                    
                    Text("No tasks yet")
                        .font(.title2)
                        .foregroundColor(.gray)
                    
                    Text("Tap the + button to add your first task")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(32)
            } else {
                List {
                    ForEach(viewModel.todos) { todo in
                        TodoRowView(todoItem: todo, viewModel: viewModel)
                    }
                    .onDelete(perform: deleteTodos)
                }
                .listStyle(PlainListStyle())
            }
        }
        .navigationTitle("My Tasks")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: {
                    showingAddTodo = true
                }) {
                    Image(systemName: "plus")
                }
            }
            
            if !viewModel.todos.isEmpty {
                ToolbarItem(placement: .secondaryAction) {
                    Button("Clear Completed") {
                        withAnimation {
                            viewModel.removeCompletedTodos()
                        }
                    }
                    .foregroundColor(.red)
                }
            }
        }
        .sheet(isPresented: $showingAddTodo) {
            AddTodoView(viewModel: viewModel)
        }
    }
    
    func deleteTodos(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                viewModel.removeTodo(at: index)
            }
        }
    }
}

#Preview {
    ContentView()
}
