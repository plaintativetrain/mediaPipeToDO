//
//  Taskboard.swift
//  mediaPipeToDO
//
//  Created by Shriyansh Agrawal on 05/09/25.
//

import Foundation

struct Taskboard: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var taskLists: [TaskList]
    let createdDate: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, taskLists, createdDate
    }
    
    init(id: UUID = UUID(), name: String, taskLists: [TaskList] = [], createdDate: Date = Date()) {
        self.id = id
        self.name = name
        self.taskLists = taskLists
        self.createdDate = createdDate
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        taskLists = try container.decode([TaskList].self, forKey: .taskLists)
        createdDate = try container.decode(Date.self, forKey: .createdDate)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(taskLists, forKey: .taskLists)
        try container.encode(createdDate, forKey: .createdDate)
    }
}
