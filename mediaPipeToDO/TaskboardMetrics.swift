//
//  TaskboardMetrics.swift
//  mediaPipeToDO
//
//  Created by GitHub Copilot on 23/10/25.
//

import Foundation

struct TaskboardMetrics {
    let totalTasks: Int
    let completedTasks: Int
    let allTasks: [TaskWithContext]
    let upcomingTasks: [TaskWithContext]
    let tasksByDay: [Date: [TaskWithContext]]

    static let empty = TaskboardMetrics(
        totalTasks: 0,
        completedTasks: 0,
        allTasks: [],
        upcomingTasks: [],
        tasksByDay: [:]
    )
}
