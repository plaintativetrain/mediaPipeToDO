//
//  FocusedValues.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 02/10/25.
//

import SwiftUI

// FocusedValues extension to expose managers for keyboard commands
struct FocusedTaskboardManagerKey: FocusedValueKey {
    typealias Value = TaskboardManager
}

struct FocusedTaskListManagerKey: FocusedValueKey {
    typealias Value = TaskListManager
}

struct FocusedSelectedSidebarItemKey: FocusedValueKey {
    typealias Value = Binding<ContentView.SidebarItem?>
}

extension FocusedValues {
    var taskboardManager: FocusedTaskboardManagerKey.Value? {
        get { self[FocusedTaskboardManagerKey.self] }
        set { self[FocusedTaskboardManagerKey.self] = newValue }
    }
    
    var taskListManager: FocusedTaskListManagerKey.Value? {
        get { self[FocusedTaskListManagerKey.self] }
        set { self[FocusedTaskListManagerKey.self] = newValue }
    }
    
    var selectedSidebarItem: FocusedSelectedSidebarItemKey.Value? {
        get { self[FocusedSelectedSidebarItemKey.self] }
        set { self[FocusedSelectedSidebarItemKey.self] = newValue }
    }
}
