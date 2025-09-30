//
//  EKEvent+Mapping.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/29/25.
//

import EventKit

extension EKEvent{
    func apply(from dto: TodoDTO, using store: EKEventStore, in calendar: EKCalendar) {
        self.calendar = calendar
        self.title = dto.title
        
        let end = dto.dueDate
        let start: Date
        if let mins = dto.durationMinutes, mins > 0 {
            start = Calendar.current.date(byAdding: .minute, value: -mins, to: end) ?? end
        } else {
            start = end
        }
        self.startDate = start
        self.endDate = end
        self.isAllDay = false
        
        self.url = makeTodoURL(id: dto.id, durationMinutes: dto.durationMinutes)
        
        // Optional alarm at task start
        self.alarms = [EKAlarm(absoluteDate: start)]
        // Optional notes:
        // self.notes = "Created by My ToDo"
    }
    
    func toDTO() -> TodoDTO {
        let parsed = parseTodoURL(self.url)
        let inferred = max(0, Int(self.endDate.timeIntervalSince(self.startDate) / 60))
        return TodoDTO(
            id: parsed.id ?? UUID(),
            title: self.title,
            dueDate: self.endDate,               // we treat end as the 'due'
            isCompleted: false,                  // Calendar events don't track completion
            createdAt: self.creationDate ?? self.startDate,
            updatedAt: self.lastModifiedDate,
            isDeleted: false,
            durationMinutes: parsed.duration ?? (inferred == 0 ? nil : inferred)
        )
    }
    
}
