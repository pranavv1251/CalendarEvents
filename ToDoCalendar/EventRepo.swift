//
//  EventRepo.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/29/25.
//

import EventKit

final class EventRepository {
    public let store: EKEventStore
    public let chooser: CalendarChooser
    
    init(store: EKEventStore) {
        self.store = store
        self.chooser = CalendarChooser(store: store)
    }
    
    /// Find event by our UUID in URL, scanning around expected end date.
    private func find(by id: UUID, near endDate: Date?, windowDays: Int = 365) async throws -> EKEvent? {
        let calendars = store.calendars(for: .event)
        guard !calendars.isEmpty else { return nil }
        
        let anchor = endDate ?? Date()
        let start = Calendar.current.date(byAdding: .day, value: -windowDays, to: anchor)!
        let end   = Calendar.current.date(byAdding: .day, value:  windowDays, to: anchor)!
        
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: calendars)
        let events = store.events(matching: predicate)
        return events.first { $0.url?.lastPathComponent == id.uuidString }
    }
    
    /// Create or update event to match DTO (duration -> start/end).
    func upsert(_ dto: TodoDTO) async throws {
        let calendar = try chooser.ensureDestinationCalendar()
        let event = try await find(by: dto.id, near: dto.dueDate) ?? EKEvent(eventStore: store)
        event.apply(from: dto, using: store, in: calendar)
        try store.save(event, span: .thisEvent, commit: true)
    }
    
    /// Fetch DTOs for all our app's events in a window (defaults to ±1 year).
    func fetchAll(around date: Date = .now, windowDays: Int = 365) async throws -> [TodoDTO] {
        let calendars = store.calendars(for: .event)
        guard !calendars.isEmpty else { return [] }
        
        let start = Calendar.current.date(byAdding: .day, value: -windowDays, to: date)!
        let end   = Calendar.current.date(byAdding: .day, value:  windowDays, to: date)!
        
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: calendars)
        return store.events(matching: predicate)
            .filter { $0.url?.host == "todo" }  // only events we created
            .map { $0.toDTO() }
    }
    
    /// Delete the matching event, if any.
    func delete(id: UUID, near endDate: Date?) async throws {
        guard let ev = try await find(by: id, near: endDate) else { return }
        try store.remove(ev, span: .thisEvent, commit: true)
    }
}
