//
//  CalendarVM.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/29/25.
//

import Foundation
import EventKit

@MainActor
extension TodoVM {
    private var eventRepo: EventRepository {
        // Reuse the same EKEventStore inside your ReminderStore
        EventRepository(store: store.store)
    }
    
    /// Ensure Calendar permission; returns true if authorized.
    func ensureCalendarAccess() async -> Bool {
        switch store.calendarAccessStatus() {
        case .authorized:
            return true
        case .notDetermined:
            do { try await store.requestCalendarAccess(); return true }
            catch { return false }
        default:
            return false
        }
    }
    
    /// Create/update the Calendar event for a given task DTO (uses durationMinutes).
    func addOrUpdateCalendarEvent(for dto: TodoDTO) {
        Task {
            guard await ensureCalendarAccess() else { return }
            try? await eventRepo.upsert(dto)
        }
    }
    
    /// Remove the Calendar event linked to this task (if present).
    func removeCalendarEvent(for dto: TodoDTO) {
        Task {
            guard await ensureCalendarAccess() else { return }
            try? await eventRepo.delete(id: dto.id, near: dto.dueDate)
        }
    }
    
    /// Optionally list all of our app's events (useful for a Calendar tab)
    func loadCalendarBackfill() {
        Task {
            guard await ensureCalendarAccess() else { return }
            _ = try? await eventRepo.fetchAll() // returns [TodoDTO] if you need it
        }
    }
}
