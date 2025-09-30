//
//  ContentView.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/28/25.
//

import SwiftUI

struct ContentView: View {
    
    @StateObject var vm = TodoVM()
    
    var body: some View {
        NavigationView{
            List{
                
                Section("New") {
                    TextField("Title", text: $vm.newTitle)
                    DatePicker("Due", selection: $vm.newDue, displayedComponents: [.date, .hourAndMinute])
                    DurationPicker(durationMinutes: $vm.selectedDuration)
                    Button("Add") { vm.add() }
                    
                }
                
                Section("Reminders") {
                    ForEach(vm.items) { t in
                        HStack {
                            Button { vm.toggle(t.id) } label: {
                                Image(systemName: t.isCompleted ? "checkmark.circle.fill" : "circle")
                            }.buttonStyle(.plain)
                            VStack(alignment: .leading) {
                                Text(t.title)
                                Text(t.dueDate, style: .date).font(.caption).foregroundStyle(.secondary)
                            }
//                            Button {
//                                vm.addOrUpdateCalendarEvent(for: t)   // where `t` is a TodoDTO in your list
//                            } label: {
//                                Label("Add to Calendar", systemImage: "calendar.badge.plus")
//                            }
//                            .buttonStyle(.borderless)

                        }
                    }
                    .onDelete { idx in idx.forEach { vm.delete(vm.items[$0].id) } }
                }
                
            }
            .navigationTitle("Reminders")
            .alert("Reminders Access Needed",
                   isPresented: $vm.permissionDenied) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Enable Reminders access in Settings to save and sync your tasks.")
            }
        }
    }
}

#Preview {
    ContentView()
}
