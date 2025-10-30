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
            AppMenuCommands(isSidebarVisible: $isSidebarVisible)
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

// Centralized app menu commands that accept a Binding so UI updates immediately
struct AppMenuCommands: Commands {
    @Binding var isSidebarVisible: Bool
    @FocusedValue(\.taskboardManager) private var taskboardManager: TaskboardManager?
    @FocusedValue(\.taskListManager) private var taskListManager: TaskListManager?
    @FocusedValue(\.selectedSidebarItem) private var selectedSidebarItem: Binding<ContentView.SidebarItem?>?

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Taskboard") {
                taskboardManager?.createNewTaskboard()
            }
            .keyboardShortcut("n", modifiers: .command)

            Button("New Task List") {
                if taskboardManager?.currentTaskboard != nil {
                    taskListManager?.createNewListDirectly()
                }
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])
            .disabled(taskboardManager?.currentTaskboard == nil)
        }

        CommandGroup(after: .pasteboard) {
            Divider()
            Button("Delete Current Taskboard") {
                if let manager = taskboardManager, let current = manager.currentTaskboard {
                    manager.deleteTaskboard(current)
                }
            }
            .keyboardShortcut(.delete, modifiers: .command)
            .disabled(taskboardManager?.currentTaskboard == nil)
        }

        CommandGroup(replacing: .sidebar) {
            Button("Go to Dashboard") {
                if let sidebarBinding = selectedSidebarItem {
                    sidebarBinding.wrappedValue = .dashboard
                    taskboardManager?.currentTaskboard = nil
                }
            }
            .keyboardShortcut("1", modifiers: .command)

            Button("Go to Calendar") {
                if let sidebarBinding = selectedSidebarItem {
                    sidebarBinding.wrappedValue = .calendar
                    taskboardManager?.currentTaskboard = nil
                }
            }
            .keyboardShortcut("2", modifiers: .command)

            Divider()

            Button("Next Taskboard") {
                if let manager = taskboardManager, !manager.taskboards.isEmpty {
                    // Use the manager to navigate via focused values is not straightforward here;
                    // call the manager to pick the next taskboard by id-based selection
                    if let current = manager.currentTaskboard,
                       let idx = manager.taskboards.firstIndex(where: { $0.id == current.id }) {
                        let next = manager.taskboards[(idx + 1) % manager.taskboards.count]
                        selectedSidebarItem?.wrappedValue = .taskboard(next)
                        manager.selectTaskboard(next)
                    } else if let first = manager.taskboards.first {
                        selectedSidebarItem?.wrappedValue = .taskboard(first)
                        manager.selectTaskboard(first)
                    }
                }
            }
            .keyboardShortcut("]", modifiers: .command)
            .disabled(taskboardManager?.taskboards.isEmpty ?? true)

            Button("Previous Taskboard") {
                if let manager = taskboardManager, !manager.taskboards.isEmpty {
                    if let current = manager.currentTaskboard,
                       let idx = manager.taskboards.firstIndex(where: { $0.id == current.id }) {
                        let prev = manager.taskboards[(idx - 1 + manager.taskboards.count) % manager.taskboards.count]
                        selectedSidebarItem?.wrappedValue = .taskboard(prev)
                        manager.selectTaskboard(prev)
                    } else if let last = manager.taskboards.last {
                        selectedSidebarItem?.wrappedValue = .taskboard(last)
                        manager.selectTaskboard(last)
                    }
                }
            }
            .keyboardShortcut("[", modifiers: .command)
            .disabled(taskboardManager?.taskboards.isEmpty ?? true)

            Divider()

            Toggle(isOn: $isSidebarVisible) {
                Text("Show Sidebar")
            }
            .keyboardShortcut("s", modifiers: [.command, .control])
        }

        CommandGroup(replacing: .windowSize) {
            // intentionally empty to avoid unwanted window menu items
        }

        CommandGroup(replacing: .help) {
            Button("mediaPipeToDO Help") {
                if let url = URL(string: "https://github.com/yourusername/mediaPipeToDO") {
                    NSWorkspace.shared.open(url)
                }
            }

            Divider()

            Link("Report an Issue", destination: URL(string: "https://github.com/yourusername/mediaPipeToDO/issues")!)
            Link("View Source Code", destination: URL(string: "https://github.com/yourusername/mediaPipeToDO")!)
        }

        CommandGroup(replacing: .appInfo) {
            Button("About mediaPipeToDO") {
                NSApplication.shared.orderFrontStandardAboutPanel(
                    options: [
                        NSApplication.AboutPanelOptionKey.applicationName: "mediaPipeToDO",
                        NSApplication.AboutPanelOptionKey.applicationVersion: "1.0.0",
                        NSApplication.AboutPanelOptionKey(rawValue: "Copyright"): "© 2025 Shriyansh Agrawal"
                    ]
                )
            }
        }
    }
}
