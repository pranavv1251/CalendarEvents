//
//  DurationPicker.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/29/25.
//

import SwiftUI



public struct DurationPicker: View {
    @Binding var durationMinutes: Int?
    
    /// Options from 15 to 240 minutes (4 hours) in 15-min steps; tweak as you like.
    private let options: [Int] = Array(stride(from: 15, through: 240, by: 15))
    
    public init(durationMinutes: Binding<Int?>) {
        self._durationMinutes = durationMinutes
    }
    
    public var body: some View {
        Picker("Duration", selection: $durationMinutes) {
            Text("None").tag(Int?.none)
            ForEach(options, id: \.self) { m in
                Text("\(m) min").tag(Int?.some(m))
            }
        }
        .pickerStyle(.menu) // or .navigationLink / .wheel depending on your UX
    }
}
