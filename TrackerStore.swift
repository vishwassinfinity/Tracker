//
//  TrackerStore.swift
//  Tracker
//
//  Created by Vishwas B S on 03/05/26.
//

import Foundation
import SwiftUI
import WidgetKit
import Combine

class TrackerStore: NSObject, ObservableObject {
    @Published var items: [TrackerItem] = []
    
    // Never change these after publishing
    static let suiteName = "group.com.vishwas.tracker"
    static let key = "tracker_items"
    
    override init() {
        super.init()
        load()
        rolloverAll()
    }
    
    var widgetItems: [TrackerItem] {
        var selected: [TrackerItem] = []
        for item in items {
            if item.isSelectedForWidget {
                selected.append(item)
            }
            if selected.count == 4 { break }
        }
        return selected
    }
    
    var widgetSlotsFilled: Int {
        var count = 0
        for item in items {
            if item.isSelectedForWidget { count += 1 }
        }
        return count
    }
    
    func load() {
        guard let defaults = UserDefaults(suiteName: TrackerStore.suiteName),
              let data = defaults.data(forKey: TrackerStore.key) else { return }
        if let decoded = try? JSONDecoder().decode([TrackerItem].self, from: data) {
            self.items = decoded
        }
    }
    
    func save() {
        guard let defaults = UserDefaults(suiteName: TrackerStore.suiteName) else { return }
        if let data = try? JSONEncoder().encode(items) {
            defaults.set(data, forKey: TrackerStore.key)
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    func rolloverAll() {
        var changed = false
        for i in items.indices {
            let before = items[i].lastUpdatedDate
            items[i].rolloverIfNeeded()
            if items[i].lastUpdatedDate != before { changed = true }
        }
        if changed { save() }
    }
    
    func addItem(name: String, emoji: String, label1: String, label2: String, showSecond: Bool) {
        var item = TrackerItem(name: name, emoji: emoji)
        item.label1 = label1
        item.label2 = label2
        item.showSecondCounter = showSecond
        item.createdDate = TrackerItem.dateFormatter.string(from: Date())
        item.lastUpdatedDate = item.todayString
        items.append(item)
        save()
    }
    
    func updateItem(id: UUID, name: String, emoji: String, label1: String, label2: String, showSecond: Bool) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].name = name
        items[idx].emoji = emoji
        items[idx].label1 = label1
        items[idx].label2 = label2
        items[idx].showSecondCounter = showSecond
        save()
    }
    
    func deleteItem(at offsets: IndexSet) {
        offsets.forEach { index in
            items.remove(at: index)
        }
        save()
    }
    
    func deleteItem(id: UUID) {
        items.removeAll { $0.id == id }
        save()
    }
    
    func incrementCount1(for id: UUID) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].incrementCount1()
        save()
    }
    
    func decrementCount1(for id: UUID) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].decrementCount1()
        save()
    }
    
    func incrementCount2(for id: UUID) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].incrementCount2()
        save()
    }
    
    func decrementCount2(for id: UUID) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].decrementCount2()
        save()
    }
    
    func toggleWidget(for id: UUID) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        if items[idx].isSelectedForWidget {
            items[idx].isSelectedForWidget = false
            save()
        } else if widgetSlotsFilled < 4 {
            items[idx].isSelectedForWidget = true
            save()
        }
    }
    
    static func loadItemsStatic() -> [TrackerItem] {
        guard let defaults = UserDefaults(suiteName: suiteName),
              let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([TrackerItem].self, from: data) else {
            return []
        }
        return decoded
    }
    
    static func saveItemsStatic(_ items: [TrackerItem]) {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return }
        if let data = try? JSONEncoder().encode(items) {
            defaults.set(data, forKey: key)
        }
    }
}
