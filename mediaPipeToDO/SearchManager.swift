//
//  SearchManager.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 06/09/25.
//

import Foundation
import SwiftUI

class SearchManager: ObservableObject {
    @Published var searchText = ""
    @Published var searchResults: [SearchResult] = []
    @Published var isShowingResults = false
    
    private let taskboardManager: TaskboardManager
    private var selectedSidebarItem: Binding<ContentView.SidebarItem?>?
    private var searchWorkItem: DispatchWorkItem?  // For debouncing
    
    init(taskboardManager: TaskboardManager) {
        self.taskboardManager = taskboardManager
    }
    
    func setSidebarBinding(_ binding: Binding<ContentView.SidebarItem?>) {
        self.selectedSidebarItem = binding
    }
    
    func search(_ query: String) {
        searchText = query
        
        // Cancel previous search if still pending
        searchWorkItem?.cancel()
        
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            searchResults = []
            isShowingResults = false
            return
        }
        
        // Create new debounced search work item
        let workItem = DispatchWorkItem { [weak self] in
            self?.performSearch(query)
        }
        searchWorkItem = workItem
        
        // Execute search after 300ms delay (debouncing)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: workItem)
    }
    
    private func performSearch(_ query: String) {
        var results: [SearchResult] = []
        
        // Search through all taskboards
        for taskboard in taskboardManager.taskboards {
            // Search in taskboard name
            if taskboard.name.localizedCaseInsensitiveContains(query) {
                results.append(SearchResult(
                    name: taskboard.name,
                    type: .taskboard,
                    taskboard: taskboard,
                    taskList: nil,
                    task: nil
                ))
            }
            
            // Search through task lists in this taskboard
            for taskList in taskboard.taskLists {
                // Search in task list name
                if taskList.name.localizedCaseInsensitiveContains(query) {
                    results.append(SearchResult(
                        name: taskList.name,
                        type: .taskList,
                        taskboard: taskboard,
                        taskList: taskList,
                        task: nil
                    ))
                }
                
                // Search in tasks
                for task in taskList.todos {
                    // Search in task title
                    if task.title.localizedCaseInsensitiveContains(query) {
                        results.append(SearchResult(
                            name: task.title,
                            type: .task,
                            taskboard: taskboard,
                            taskList: taskList,
                            task: task
                        ))
                    }
                    
                    // Search in subtasks (represented as tasks)
                    for subtask in task.subtasks {
                        if subtask.title.localizedCaseInsensitiveContains(query) {
                            results.append(SearchResult(
                                name: subtask.title,
                                type: .task,
                                taskboard: taskboard,
                                taskList: taskList,
                                task: subtask
                            ))
                        }
                    }
                }
            }
        }
        
        // Sort results by type priority (tasks first, then task lists, then taskboards)
        results.sort(by: { lhs, rhs in
            if lhs.type.priority != rhs.type.priority {
                return lhs.type.priority < rhs.type.priority
            }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        })
        
        searchResults = results
        isShowingResults = !results.isEmpty
    }
    
    func selectResult(_ result: SearchResult) {
        // Navigate to the result
        if let taskboard = result.taskboard {
            // Switch to the taskboard first
            taskboardManager.selectTaskboard(taskboard)
            
            // Update sidebar selection
            selectedSidebarItem?.wrappedValue = .taskboard(taskboard)
        }
        
        // Clear search
        clearSearch()
    }
    
    func clearSearch() {
        searchText = ""
        searchResults = []
        isShowingResults = false
        searchWorkItem?.cancel()  // Cancel any pending search
    }
}
