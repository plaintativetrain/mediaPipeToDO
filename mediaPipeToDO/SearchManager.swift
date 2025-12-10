//
//  SearchManager.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 06/09/25.
//

import Combine
import Foundation
import SwiftUI

@MainActor
class SearchManager: ObservableObject {
    @Published var searchText = ""
    @Published var searchResults: [SearchResult] = []
    @Published var isShowingResults = false
    @Published var highlightedIndex: Int? = nil
    @Published private(set) var lastNavigationSource: NavigationSource = .keyboard
    
    private let taskboardManager: TaskboardManager
    private var selectedSidebarItem: Binding<ContentView.SidebarItem?>?
    private var searchWorkItem: DispatchWorkItem?  // For debouncing
    private let searchQueue = DispatchQueue(label: "com.mediapipetodo.search", qos: .userInitiated)
    private var cancellables: Set<AnyCancellable> = []
    private var searchIndex: [SearchIndexEntry] = []
    private let maxVisibleResults = 10

    enum NavigationSource {
        case keyboard
        case mouse
    }
    
    init(taskboardManager: TaskboardManager) {
        self.taskboardManager = taskboardManager
        rebuildIndex()

        taskboardManager.$metrics
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.rebuildIndex()
            }
            .store(in: &cancellables)
        taskboardManager.$taskboards
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.rebuildIndex()
            }
            .store(in: &cancellables)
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
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            DispatchQueue.main.async { [weak self] in
                self?.searchResults = []
                self?.isShowingResults = false
            }
            return
        }

        let lowercaseQuery = trimmed.lowercased()
        let indexSnapshot = searchIndex

        searchQueue.async { [weak self] in
            guard let self else { return }

            let filtered = indexSnapshot.filter { entry in
                entry.searchKey.contains(lowercaseQuery)
            }

            let sorted = filtered.sorted { lhs, rhs in
                if lhs.type.priority != rhs.type.priority {
                    return lhs.type.priority < rhs.type.priority
                }
                return lhs.displayName.localizedCaseInsensitiveCompare(rhs.displayName) == .orderedAscending
            }

            let results = sorted.map { entry in
                SearchResult(
                    name: entry.displayName,
                    type: entry.type,
                    taskboard: entry.taskboard,
                    taskList: entry.taskList,
                    task: entry.task
                )
            }

            Task { @MainActor [weak self] in
                guard let self else { return }
                guard self.searchText.trimmingCharacters(in: .whitespacesAndNewlines) == trimmed else { return }
                self.searchResults = results
                self.isShowingResults = !results.isEmpty
                self.highlightedIndex = results.isEmpty ? nil : 0
                self.lastNavigationSource = .keyboard
            }
        }
    }
    
    func selectResult(_ result: SearchResult) {
        // Navigate to the result - defer to avoid publishing changes during view update
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            
            if let taskboard = result.taskboard {
                // Switch to the taskboard first
                self.taskboardManager.selectTaskboard(taskboard)

                // Update sidebar selection
                if let selectedSidebarItem = self.selectedSidebarItem {
                    selectedSidebarItem.wrappedValue = .taskboard(taskboard)
                }
            }
            
            // Clear search
            self.clearSearch()
        }
    }

    func selectHighlightedResult() {
        guard let highlighted else { return }
        selectResult(highlighted)
    }

    func moveHighlight(by delta: Int) {
        let count = min(searchResults.count, maxVisibleResults)
        guard count > 0 else {
            Task { @MainActor in
                self.highlightedIndex = nil
                self.lastNavigationSource = .keyboard
            }
            return
        }

        let current = highlightedIndex ?? (delta > 0 ? -1 : count)
        let normalized = (current + delta + count) % count
        Task { @MainActor in
            self.highlightedIndex = normalized
            self.lastNavigationSource = .keyboard
        }
    }

    func highlight(_ index: Int) {
        let count = min(searchResults.count, maxVisibleResults)
        guard index >= 0, index < count else { return }
        Task { @MainActor in
            self.highlightedIndex = index
            self.lastNavigationSource = .mouse
        }
    }

    private var highlighted: SearchResult? {
        guard let index = highlightedIndex, index >= 0, index < searchResults.count else { return nil }
        return searchResults[index]
    }
    
    func clearSearch() {
        searchText = ""
        searchResults = []
        isShowingResults = false
        searchWorkItem?.cancel()  // Cancel any pending search
        highlightedIndex = nil
    }

    private func rebuildIndex() {
        var updated: [SearchIndexEntry] = []

        for taskboard in taskboardManager.taskboards {
            let boardName = taskboard.name
            updated.append(SearchIndexEntry(
                displayName: boardName,
                searchKey: boardName.lowercased(),
                type: .taskboard,
                taskboard: taskboard,
                taskList: nil,
                task: nil
            ))

            for taskList in taskboard.taskLists {
                let listName = taskList.name
                updated.append(SearchIndexEntry(
                    displayName: listName,
                    searchKey: listName.lowercased(),
                    type: .taskList,
                    taskboard: taskboard,
                    taskList: taskList,
                    task: nil
                ))

                for todo in taskList.todos {
                    appendTodoEntries(todo, in: taskList, taskboard: taskboard, updated: &updated)
                }
            }
        }

        searchIndex = updated
    }

    private func appendTodoEntries(_ todo: TodoItem, in taskList: TaskList, taskboard: Taskboard, updated: inout [SearchIndexEntry]) {
        let title = todo.title
        if !title.isEmpty {
            updated.append(SearchIndexEntry(
                displayName: title,
                searchKey: title.lowercased(),
                type: .task,
                taskboard: taskboard,
                taskList: taskList,
                task: todo
            ))
        }

        for subtask in todo.subtasks {
            appendTodoEntries(subtask, in: taskList, taskboard: taskboard, updated: &updated)
        }
    }

    private struct SearchIndexEntry {
        let displayName: String
        let searchKey: String
        let type: SearchResult.SearchResultType
        let taskboard: Taskboard?
        let taskList: TaskList?
        let task: TodoItem?
    }
}
