//
//  ContentView.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

struct ContentView: View {
    @Environment(\.isSidebarVisible) private var isSidebarVisible: Binding<Bool>
    @StateObject private var taskboardManager = TaskboardManager()
    @StateObject private var taskListManager = TaskListManager()
    @StateObject private var searchManager: SearchManager
    @State private var isHoveringAddArea = false
    @State private var columnVisibility = NavigationSplitViewVisibility.all
    @State private var selectedSidebarItem: SidebarItem? = nil
    @State private var hasAppeared = false
    @FocusState private var isSearchBarFocused: Bool
    
    init() {
        let taskboardManager = TaskboardManager()
        let searchManager = SearchManager(taskboardManager: taskboardManager)
        
        self._taskboardManager = StateObject(wrappedValue: taskboardManager)
        self._searchManager = StateObject(wrappedValue: searchManager)
    }
    
    enum SidebarItem {
        case dashboard
        case calendar
        case taskboard(Taskboard)
    }
    
    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            if isSidebarVisible.wrappedValue {
                sidebarView
            }
        } detail: {
            mainContentView
        }
        .toolbar(removing: .title)
        .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
        .navigationSplitViewStyle(.balanced)
        .focusedSceneValue(\.taskboardManager, taskboardManager)
        .focusedSceneValue(\.taskListManager, taskListManager)
        .focusedSceneValue(\.selectedSidebarItem, $selectedSidebarItem)
        .onAppear {
            taskListManager.setTaskboardManager(taskboardManager)
            // Set initial selection to dashboard
            if selectedSidebarItem == nil {
                selectedSidebarItem = .dashboard
                // Clear any auto-selected taskboard from loading
                taskboardManager.currentTaskboard = nil
            }
            hasAppeared = true
        }
    .onChange(of: taskboardManager.currentTaskboard) { _,_  in
                taskListManager.updateFromCurrentTaskboard()
                // Only sync sidebar selection after initial appearance
                // This prevents auto-selecting a taskboard on app launch
                if hasAppeared {
                    if let current = taskboardManager.currentTaskboard {
                        selectedSidebarItem = .taskboard(current)
                    }
                }
        }
        .sheet(isPresented: $taskboardManager.showingNewTaskboardDialog) {
            NewTaskboardDialog(taskboardManager: taskboardManager)
        }
        .sheet(isPresented: $taskboardManager.showingRenameDialog) {
            RenameTaskboardDialog(taskboardManager: taskboardManager)
        }
        .alert("Delete Taskboard", isPresented: $taskboardManager.showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                if let taskboardToDelete = taskboardManager.taskboardToDelete {
                    taskboardManager.confirmDeleteTaskboard(taskboardToDelete)
                }
            }
        } message: {
            if let taskboardToDelete = taskboardManager.taskboardToDelete {
                Text("Are you sure you want to delete \"\(taskboardToDelete.name)\"? This will permanently delete all lists and tasks in this taskboard.")
            }
        }
    }
    
    private var sidebarView: some View {
        ZStack {
            Color(.windowBackgroundColor)
                .opacity(0.1) // Adjust for desired translucency
            VStack(alignment: .leading, spacing: 0) {
                // Dashboard item (at the top)
                VStack(spacing: 0) {
                    dashboardSidebarItem()
                        .padding(.horizontal, 8)
                        .padding(.top, 16)
                        .padding(.bottom, 8)
                }
                
                // Calendar item
                VStack(spacing: 0) {
                    calendarSidebarItem()
                        .padding(.horizontal, 8)
                        .padding(.bottom, 12)
                }
                
                // Header
                HStack {
                    Text("Taskboards")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    Spacer()
                    Button(action: {
                        taskboardManager.createNewTaskboard()
                    }) {
                        Image(systemName: "plus")
                            .font(.title3)
                            .foregroundColor(.yellow)
                    }
                    .buttonStyle(.plain)
                    .help("Create New Taskboard")
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 12)
                
                // Taskboard list
                ScrollView {
                    LazyVStack(spacing: 4) {
                        
                        // Taskboard items
                        ForEach(taskboardManager.taskboards) { taskboard in
                            taskboardRow(taskboard)
                        }
                        
                        // Empty state for taskboards
                        if taskboardManager.taskboards.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "square.stack.3d.up")
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray.opacity(0.6))
                                
                                Text("No taskboards yet")
                                    .font(.body)
                                    .foregroundColor(.gray)
                                
                                Text("Create your first taskboard to get started")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                                
                                Button("Create Taskboard") {
                                    taskboardManager.createNewTaskboard()
                                }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                                    .foregroundColor(.yellow)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 20)
                        }
                    }
                    .padding(.horizontal, 8)
                }
                
                Spacer()
            }
            .frame(minWidth: 220, maxWidth: 500, maxHeight: .infinity)
        }    
    }
    
    private func calendarSidebarItem() -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Image(systemName: "calendar")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.blue)
                        .frame(width: 20, height: 20)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Calendar")
                            .font(.body)
                            .fontWeight(isCalendarSelected ? .medium : .regular)
                            .foregroundColor(.primary)
                            .lineLimit(1)
                    }
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    isCalendarSelected ?
                    AnyView(RoundedRectangle(cornerRadius: 8).fill(Color.blue.opacity(0.15))) :
                    AnyView(Color.clear)
                )
                .overlay(
                    isCalendarSelected ?
                    RoundedRectangle(cornerRadius: 8).stroke(Color.blue.opacity(0.3), lineWidth: 1) : nil
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedSidebarItem = .calendar
                    taskboardManager.currentTaskboard = nil
                }
            }
        }
    }
    
    private func dashboardSidebarItem() -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.green)
                        .frame(width: 20, height: 20)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Dashboard")
                            .font(.body)
                            .fontWeight(isDashboardSelected ? .medium : .regular)
                            .foregroundColor(.primary)
                            .lineLimit(1)
                    }
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    isDashboardSelected ?
                    AnyView(RoundedRectangle(cornerRadius: 8).fill(Color.green.opacity(0.15))) :
                    AnyView(Color.clear)
                )
                .overlay(
                    isDashboardSelected ?
                    RoundedRectangle(cornerRadius: 8).stroke(Color.green.opacity(0.3), lineWidth: 1) : nil
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedSidebarItem = .dashboard
                    taskboardManager.currentTaskboard = nil
                }
            }
        }
    }
    
    private var isCalendarSelected: Bool {
        if case .calendar = selectedSidebarItem {
            return true
        }
        return false
    }
    
    private var isDashboardSelected: Bool {
        if case .dashboard = selectedSidebarItem {
            return true
        }
        return false
    }
    
    private func taskboardRow(_ taskboard: Taskboard) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Image(systemName: "square.stack.3d.up")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.yellow)
                        .frame(width: 20, height: 20)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(taskboard.name)
                            .font(.body)
                            .fontWeight(isTaskboardSelected(taskboard) ? .medium : .regular)
                            .foregroundColor(.primary)
                            .lineLimit(1)
                    }
                    Spacer()
                    Menu {
                        Button("Rename") {
                            taskboardManager.renameTaskboard(taskboard)
                        }
                        Divider()
                        Button("Delete", role: .destructive) {
                            taskboardManager.deleteTaskboard(taskboard)
                        }
                    } label: {
                        ZStack {
                            Color.clear
                                .frame(width: 24, height: 24)
                                .contentShape(Rectangle())
                            Image(systemName: "ellipsis")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    .opacity(isTaskboardSelected(taskboard) ? 1.0 : 0.6)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    isTaskboardSelected(taskboard) ?
                    AnyView(RoundedRectangle(cornerRadius: 8).fill(Color.yellow.opacity(0.15))) :
                    AnyView(Color.clear)
                )
                .overlay(
                    isTaskboardSelected(taskboard) ?
                    RoundedRectangle(cornerRadius: 8).stroke(Color.yellow.opacity(0.3), lineWidth: 1) : nil
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedSidebarItem = .taskboard(taskboard)
                    taskboardManager.selectTaskboard(taskboard)
                }
                .contextMenu {
                    Button("Rename") {
                        taskboardManager.renameTaskboard(taskboard)
                    }
                    Divider()
                    Button("Delete", role: .destructive) {
                        taskboardManager.deleteTaskboard(taskboard)
                    }
                }
            }
        }
    }
    
    private func isTaskboardSelected(_ taskboard: Taskboard) -> Bool {
        if case .taskboard(let selectedTaskboard) = selectedSidebarItem {
            return selectedTaskboard.id == taskboard.id
        }
        return taskboardManager.currentTaskboard?.id == taskboard.id
    }
    
    private var mainContentView: some View {
        ZStack {
            // Uniform dark background for main content
            Color(red: 0.10, green: 0.10, blue: 0.10)
                .ignoresSafeArea(.all, edges: .all)
                .contentShape(Rectangle())
                .onTapGesture {
                    // Click empty space to unfocus all text fields
                    hideKeyboard()
                    // Clear search if active
                    if searchManager.isShowingResults {
                        searchManager.clearSearch()
                    }
                }
            VStack(spacing: 0) {
                // Spacer to push content below the search bar
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: 56) // Height of search bar
                // Main content area
                if case .dashboard = selectedSidebarItem {
                    DashboardView(
                        selectedSidebarItem: $selectedSidebarItem,
                        taskListManager: taskListManager
                    )
                    .environmentObject(taskboardManager)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if case .calendar = selectedSidebarItem {
                    CalendarView()
                        .environmentObject(taskboardManager)
                        .frame(maxWidth: CGFloat.infinity, maxHeight: CGFloat.infinity)
                } else if case .taskboard(let selectedTaskboard) = selectedSidebarItem {
                    TaskboardDetailView(
                        taskboard: selectedTaskboard,
                        taskboardManager: taskboardManager,
                        taskListManager: taskListManager
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if taskboardManager.currentTaskboard == nil {
                    VStack(spacing: 20) {
                        Image(systemName: "square.stack.3d.up")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        Text("No taskboard selected")
                            .font(.title2)
                            .foregroundColor(.gray)
                        Text("Select a taskboard from the sidebar or create a new one")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(32)
                } else {
                    VStack {
                        // ...existing code...
                    }
                }
            }
            // Global Search Bar overlay - positioned at the very top
            VStack {
                GlobalSearchBar(
                    searchManager: searchManager,
                    selectedSidebarItem: $selectedSidebarItem,
                    isSearchBarFocused: $isSearchBarFocused // Pass FocusState binding
                )
                .background(Color.clear)
                .zIndex(1000)
                Spacer()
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
                Text("Are you sure you want to delete \"\(listToDelete.name)\"? This will delete all the tasks, and this action cannot be undone.")
            }
        }
    }
    
    private func hideKeyboard() {
        NSApp.keyWindow?.makeFirstResponder(nil)
    }
    
    // MARK: - Keyboard Navigation Helpers
    
    func selectNextTaskboard() {
        guard !taskboardManager.taskboards.isEmpty else { return }
        
        if let current = taskboardManager.currentTaskboard,
           let currentIndex = taskboardManager.taskboards.firstIndex(where: { $0.id == current.id }) {
            let nextIndex = (currentIndex + 1) % taskboardManager.taskboards.count
            let nextTaskboard = taskboardManager.taskboards[nextIndex]
            selectedSidebarItem = .taskboard(nextTaskboard)
            taskboardManager.selectTaskboard(nextTaskboard)
        } else {
            // No current taskboard, select first
            let firstTaskboard = taskboardManager.taskboards[0]
            selectedSidebarItem = .taskboard(firstTaskboard)
            taskboardManager.selectTaskboard(firstTaskboard)
        }
    }
    
    func selectPreviousTaskboard() {
        guard !taskboardManager.taskboards.isEmpty else { return }
        
        if let current = taskboardManager.currentTaskboard,
           let currentIndex = taskboardManager.taskboards.firstIndex(where: { $0.id == current.id }) {
            let previousIndex = (currentIndex - 1 + taskboardManager.taskboards.count) % taskboardManager.taskboards.count
            let previousTaskboard = taskboardManager.taskboards[previousIndex]
            selectedSidebarItem = .taskboard(previousTaskboard)
            taskboardManager.selectTaskboard(previousTaskboard)
        } else {
            // No current taskboard, select last
            let lastTaskboard = taskboardManager.taskboards[taskboardManager.taskboards.count - 1]
            selectedSidebarItem = .taskboard(lastTaskboard)
            taskboardManager.selectTaskboard(lastTaskboard)
        }
    }
}

#Preview {
    ContentView()
}
