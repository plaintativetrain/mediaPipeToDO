//
//  Taskboard.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import Foundation

struct Taskboard: Identifiable, Codable, Equatable {
    let id = UUID()
    var name: String
    var taskLists: [TaskList]
    let createdDate: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, taskLists, createdDate
    }
    
    init(name: String) {
        self.name = name
        self.taskLists = []
        self.createdDate = Date()
    }
}
