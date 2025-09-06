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
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.isSidebarVisible, $isSidebarVisible)
                .background(WindowAccessor())
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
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
            }
        }
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {}
}
