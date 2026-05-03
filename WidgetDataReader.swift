//
//  WidgetDataReader.swift
//  Tracker
//
//  Created by Vishwas B S on 03/05/26.
//

import Foundation

struct WidgetDataReader {
    static func loadItems() -> [TrackerItem] {
        guard let defaults = UserDefaults(suiteName: TrackerStore.suiteName),
              let data = defaults.data(forKey: TrackerStore.key),
              var decoded = try? JSONDecoder().decode([TrackerItem].self, from: data) else {
            return []
        }
        for i in decoded.indices {
            decoded[i].rolloverIfNeeded()
        }
        var selected: [TrackerItem] = []
        for item in decoded {
            if item.isSelectedForWidget {
                selected.append(item)
            }
            if selected.count == 4 { break }
        }
        return selected
    }
}
