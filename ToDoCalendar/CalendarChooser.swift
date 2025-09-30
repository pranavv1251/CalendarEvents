//
//  CalendarChooser.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/29/25.
//

import EventKit

final class CalendarChooser {
    private let store: EKEventStore
    init(store: EKEventStore) { self.store = store }
    
    /// Choose or create a target calendar for events.
    func ensureDestinationCalendar() throws -> EKCalendar {
        if let def = store.defaultCalendarForNewEvents { return def }
        
        // Create a dedicated calendar
        let cal = EKCalendar(for: .event, eventStore: store)
        cal.title = "My ToDo"
        
        // Prefer iCloud if available, else Local, else first source
        cal.source =
        store.sources.first(where: { $0.sourceType == .calDAV && $0.title.contains("iCloud") }) ??
        store.sources.first(where: { $0.sourceType == .local }) ??
        store.sources.first!
        
        try store.saveCalendar(cal, commit: true)
        return cal
    }
}
