//
//  TodoVM.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/28/25.
//

import Foundation
import EventKit

@MainActor
final class TodoVM: ObservableObject {
    let store = ReminderStore()
    
    private lazy var repo = ReminderRepo(store: store.store)
    
    @Published var items: [TodoDTO] = []
    @Published var newTitle: String = ""
    @Published var newDue = Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now
    @Published var permissionDenied = false
    @Published var selectedDuration: Int? = 30
    
    init(){
        observeChanges()
        Task{
            await ensureAccessAndLoad()
        }
    }
    
    func ensureAccessAndLoad() async {
        switch store.status() {
        case .authorized:
            await reload()
        case .notDetermined:
            do { try await store.requestAccess(); await reload() }
            catch { permissionDenied = true }
        case .denied:
            permissionDenied = true
        }
    }
    
    func add(){
        guard !newTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let dto = TodoDTO(id: UUID(), title: newTitle, dueDate: newDue,
                          isCompleted: false, createdAt: .now, updatedAt: .now, isDeleted: false, durationMinutes: selectedDuration)
        Task { try? await repo.upsert(dto); newTitle = ""; selectedDuration = 30; try? await reload() }
    }
    
    func reload() async {
        do { items = try await repo.fetchAll(includeCompleted: true) }
        catch { print(error) }
    }
    
    func toggle(_ id: UUID) {
        Task { try? await repo.toggleComplete(id: id); try? await reload() }
    }
    
    func delete(_ id: UUID) {
        Task { try? await repo.delete(id: id); try? await reload() }
    }
    
    private func observeChanges() {
        NotificationCenter.default.addObserver(
            forName: .EKEventStoreChanged,
            object: store.store,
            queue: .main
        ) { [weak self] _ in
            Task { await self?.reload() } // iCloud/device changes
        }
    }
    
    
}
