//
//  SearchResult.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 06/09/25.
//

import Foundation

struct SearchResult: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let type: SearchResultType
    let taskboard: Taskboard?
    let taskList: TaskList?
    let task: TodoItem?

    var taskboardName: String? {
        taskboard?.name
    }
    
    // Custom Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(name)
        hasher.combine(type)
        hasher.combine(taskboard?.id)
        hasher.combine(taskList?.id)
        hasher.combine(task?.id)
    }
    
    // Custom Equatable conformance
    static func == (lhs: SearchResult, rhs: SearchResult) -> Bool {
        return lhs.id == rhs.id &&
               lhs.name == rhs.name &&
               lhs.type == rhs.type &&
               lhs.taskboard?.id == rhs.taskboard?.id &&
               lhs.taskList?.id == rhs.taskList?.id &&
               lhs.task?.id == rhs.task?.id
    }
    
    enum SearchResultType: String, CaseIterable {
        case task = "task"
        case taskList = "tasklist"  
        case taskboard = "taskboard"
        
        var displayName: String {
            switch self {
            case .task:
                return "Task"
            case .taskList:
                return "Tasklist"
            case .taskboard:
                return "Taskboard"
            }
        }
        
        var priority: Int {
            switch self {
            case .task: return 1
            case .taskList: return 2
            case .taskboard: return 3
            }
        }
    }
}