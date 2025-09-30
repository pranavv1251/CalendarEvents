//
//  TodoModel.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/28/25.
//

import Foundation

struct TodoDTO: Identifiable, Equatable {
    let id: UUID
    var title: String
    var dueDate: Date
    var isCompleted: Bool
    var createdAt: Date
    var updatedAt: Date?
    var isDeleted: Bool
    var durationMinutes: Int? = 30
}
