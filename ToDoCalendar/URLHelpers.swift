//
//  URLHelpers.swift
//  ToDoCalendar
//
//  Created by Pranav Gangurde on 9/29/25.
//

import Foundation

func makeTodoURL(id: UUID, durationMinutes: Int?) -> URL? {
    var comps = URLComponents()
    comps.scheme = "todoapp"
    comps.host   = "todo"
    comps.path   = "/\(id.uuidString)"
    if let d = durationMinutes { comps.queryItems = [URLQueryItem(name: "dur", value: "\(d)")] }
    return comps.url
}


func parseTodoURL(_ url: URL?) -> (id: UUID?, duration: Int?) {
    guard let url else { return (nil, nil) }
    let id = UUID(uuidString: url.lastPathComponent)
    let dur = URLComponents(url: url, resolvingAgainstBaseURL: false)?
        .queryItems?.first(where: { $0.name == "dur" })?.value.flatMap(Int.init)
    return (id, dur)
}
