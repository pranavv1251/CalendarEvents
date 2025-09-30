//
//  ReminderRepo.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/28/25.
//

import EventKit

final class ReminderRepo{
    public var store: EKEventStore
    
    init(store: EKEventStore) {
        self.store = store
    }
    
    func upsert(_ dto: TodoDTO) async throws {
        let reminder = try await find(by: dto.id) ?? EKReminder(eventStore: store)
        reminder.apply(from: dto, using: store)
        try store.save(reminder, commit: true)
    }
    
    // Read
    func fetchAll(includeCompleted: Bool = true) async throws -> [TodoDTO] {
        let calendars = store.calendars(for: .reminder)
        let predicate = store.predicateForReminders(in: calendars)
        return try await withCheckedThrowingContinuation { cont in
            store.fetchReminders(matching: predicate) { reminders in
                let dtos = (reminders ?? [])
                    .filter { includeCompleted || !$0.isCompleted }
                    .map { $0.toDTO() }
                cont.resume(returning: dtos)
            }
        }
    }
    
    // Update complete
    func toggleComplete(id: UUID) async throws {
        guard let r = try await find(by: id) else { return }
        r.isCompleted.toggle()
        r.completionDate = r.isCompleted ? Date() : nil
        try store.save(r, commit: true)
    }
    
    // Delete
    func delete(id: UUID) async throws {
        guard let r = try await find(by: id) else { return }
        try store.remove(r, commit: true)
    }
    
    private func find(by id: UUID) async throws -> EKReminder? {
        let calendars = store.calendars(for: .reminder)
        guard !calendars.isEmpty else { return nil }
        let predicate = store.predicateForReminders(in: calendars)
        
        let reminders: [EKReminder] = try await withCheckedThrowingContinuation { cont in
            store.fetchReminders(matching: predicate) { cont.resume(returning: $0 ?? []) }
        }
        return reminders.first { $0.url?.lastPathComponent == id.uuidString }
    }


    
}
