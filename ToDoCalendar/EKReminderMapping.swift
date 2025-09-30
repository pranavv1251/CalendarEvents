//
//  EKReminderMapping.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/28/25.
//

import EventKit

extension TodoDTO{
    var urlForID: URL? {
        URL(string: "todoapp://todo/\(id.uuidString)")
    }
}

extension EKReminder{
    func apply(from dto: TodoDTO, using store: EKEventStore){
        title = dto.title
        
        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: dto.dueDate)
        dueDateComponents = comps
        
        isCompleted = dto.isCompleted
        completionDate = dto.isCompleted ? (dto.updatedAt ?? Date()) : nil
        
        url = dto.urlForID
        
        if calendar == nil{
            calendar = store.defaultCalendarForNewReminders() ?? store.calendars(for: .reminder).first
        }
        
    }
    
    func toDTO() -> TodoDTO{
        let uuid = url.flatMap {
            UUID(uuidString: $0.lastPathComponent)
        } ?? UUID()
        
        let due = dueDateComponents.flatMap {
            Calendar.current.date(from: $0) ?? Date()
        }
        
        return TodoDTO(
            id: uuid,
            title: title ?? "",
            dueDate: due ?? Date(),
            isCompleted: isCompleted,
            createdAt: creationDate ?? Date(),
            updatedAt: lastModifiedDate,
            isDeleted: false
        )
        
    }
    
}
