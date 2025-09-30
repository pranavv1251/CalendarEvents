//
//  ReminderStore.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/28/25.
//

import EventKit

final class ReminderStore{
    let store = EKEventStore()
    
    enum Access {
        case authorized, denied, notDetermined
    }
    
    func status() -> Access {
        switch EKEventStore.authorizationStatus(for: .reminder) {
        case .authorized: return .authorized
        case .notDetermined: return .notDetermined
        default: return .denied
        }
    }
    
    func requestAccess() async throws {
        try await store.requestFullAccessToReminders()
    }
    
    func requestCalendarAccess() async throws {
        try await store.requestFullAccessToEvents()
    }
    
    func calendarAccessStatus() -> EKAuthorizationStatus {
        EKEventStore.authorizationStatus(for: .event)
    }
    
}
