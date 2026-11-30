//
//  LibraryMenuConfig.swift
//  School Chimes
//
//  ⚠️ TEMPORARY — the dashboard menu API does not return the Library menu yet,
//  so it is appended locally on both dashboards to make the module reachable
//  for testing.
//
//  When the backend starts sending it:
//    1. set `Menu_id.library` to the real id, and
//    2. set `appendLocally` to false (the server entry is then used as is).
//
//  Nothing else has to change — if the server already sends the menu, the
//  helper below leaves the list untouched rather than adding a duplicate.
//

import Foundation

enum LibraryMenuConfig {

    /// Appends the Library menu when the server has not sent it.
    static let appendLocally = true

    /// Returns `menus` with the Library entry added at the end when missing.
    static func appending(to menus: [MenuDetail]?) -> [MenuDetail] {
        var list = menus ?? []
        guard appendLocally, !list.contains(where: { $0.id == Menu_id.library }) else {
            return list
        }
        list.append(
            MenuDetail(id: Menu_id.library,
                       name: "Library".translated(),
                       unread_count: 0,
                       description: "Issued books, transactions and fines".translated())
        )
        return list
    }
}
