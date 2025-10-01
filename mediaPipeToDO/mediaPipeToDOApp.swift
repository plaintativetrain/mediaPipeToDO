//
//  mediaPipeToDOApp.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import SwiftUI

// Custom environment key for sidebar visibility
struct IsSidebarVisibleKey: EnvironmentKey {
    static let defaultValue: Binding<Bool> = .constant(true)
}

extension EnvironmentValues {
    var isSidebarVisible: Binding<Bool> {
        get { self[IsSidebarVisibleKey.self] }
        set { self[IsSidebarVisibleKey.self] = newValue }
    }
}

@main
struct mediaPipeToDOApp: App {
    @State private var isSidebarVisible: Bool = true
    @FocusedValue(\.taskboardManager) private var taskboardManager: TaskboardManager?
    @FocusedValue(\.taskListManager) private var taskListManager: TaskListManager?
    @FocusedValue(\.selectedSidebarItem) private var selectedSidebarItem: Binding<ContentView.SidebarItem?>?
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.isSidebarVisible, $isSidebarVisible)
                .background(WindowAccessor())
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(after: .newItem) {
                Button("New Taskboard") {
                    taskboardManager?.createNewTaskboard()
                }
                .keyboardShortcut("t", modifiers: .control)
                
                Button("New Task List") {
                    if taskboardManager?.currentTaskboard != nil {
                        taskListManager?.createNewListDirectly()
                    }
                }
                .keyboardShortcut("t", modifiers: [.control, .shift])
                .disabled(taskboardManager?.currentTaskboard == nil)
            }
            
            CommandGroup(after: .sidebar) {
                Button("Next Taskboard") {
                    // We need to call through the ContentView since it has the selection logic
                    if let manager = taskboardManager, !manager.taskboards.isEmpty {
                        navigateTaskboards(forward: true)
                    }
                }
                .keyboardShortcut("]", modifiers: .control)
                .disabled(taskboardManager?.taskboards.isEmpty ?? true)
                
                Button("Previous Taskboard") {
                    if let manager = taskboardManager, !manager.taskboards.isEmpty {
                        navigateTaskboards(forward: false)
                    }
                }
                .keyboardShortcut("[", modifiers: .control)
                .disabled(taskboardManager?.taskboards.isEmpty ?? true)

                    Button("Delete Current Taskboard") {
                        if let manager = taskboardManager, let current = manager.currentTaskboard {
                            manager.deleteTaskboard(current)
                        }
                    }
                    .keyboardShortcut("w", modifiers: .control)
                    .disabled(taskboardManager?.currentTaskboard == nil)
            }
        }
    }
    
    // Helper to navigate taskboards
    private func navigateTaskboards(forward: Bool) {
        guard let manager = taskboardManager,
              let sidebarBinding = selectedSidebarItem else { return }
        
        let taskboards = manager.taskboards
        guard !taskboards.isEmpty else { return }
        
        let currentIndex: Int
        if let current = manager.currentTaskboard,
           let index = taskboards.firstIndex(where: { $0.id == current.id }) {
            currentIndex = index
        } else {
            currentIndex = forward ? -1 : 0
        }
        
        let nextIndex: Int
        if forward {
            nextIndex = (currentIndex + 1) % taskboards.count
        } else {
            nextIndex = (currentIndex - 1 + taskboards.count) % taskboards.count
        }
        
        let targetTaskboard = taskboards[nextIndex]
        sidebarBinding.wrappedValue = .taskboard(targetTaskboard)
        manager.selectTaskboard(targetTaskboard)
    }
}

struct WindowAccessor: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            if let window = view.window {
                window.titlebarAppearsTransparent = true
                window.titleVisibility = .hidden
                window.styleMask.insert(.fullSizeContentView)
                window.tabbingMode = .disallowed
                window.collectionBehavior.remove(.fullScreenPrimary)
                window.collectionBehavior.remove(.fullScreenAuxiliary)
                window.styleMask.remove(.fullScreen)
                // Force windowed mode and prevent fullscreen toggle
                window.collectionBehavior = [.managed, .participatesInCycle]
                // Set minimum window size to accommodate calendar with 6 rows
                window.minSize = NSSize(width: 1000, height: 700)
            }
        }
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {}
}
