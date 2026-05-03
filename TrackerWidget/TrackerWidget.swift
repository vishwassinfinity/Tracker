//
//  TrackerWidget.swift
//  TrackerWidget
//
//  Created by Vishwas B S on 03/05/26.
//

import WidgetKit
import SwiftUI
import AppIntents

struct IncrementCount1Intent: AppIntent {
    static var title: LocalizedStringResource = "Increment Counter 1"
    
    @Parameter(title: "Item ID")
    var itemID: String
    
    init() {}
    
    init(itemID: String) {
        self.itemID = itemID
    }
    
    func perform() async throws -> some IntentResult {
        var items = TrackerStore.loadItemsStatic()
        if let idx = items.firstIndex(where: { $0.id.uuidString == itemID }) {
            items[idx].incrementCount1()
            TrackerStore.saveItemsStatic(items)
        }
        return .result()
    }
}

struct DecrementCount1Intent: AppIntent {
    static var title: LocalizedStringResource = "Decrement Counter 1"
    
    @Parameter(title: "Item ID")
    var itemID: String
    
    init() {}
    
    init(itemID: String) {
        self.itemID = itemID
    }
    
    func perform() async throws -> some IntentResult {
        var items = TrackerStore.loadItemsStatic()
        if let idx = items.firstIndex(where: { $0.id.uuidString == itemID }) {
            items[idx].decrementCount1()
            TrackerStore.saveItemsStatic(items)
        }
        return .result()
    }
}

struct IncrementCount2Intent: AppIntent {
    static var title: LocalizedStringResource = "Increment Counter 2"
    
    @Parameter(title: "Item ID")
    var itemID: String
    
    init() {}
    
    init(itemID: String) {
        self.itemID = itemID
    }
    
    func perform() async throws -> some IntentResult {
        var items = TrackerStore.loadItemsStatic()
        if let idx = items.firstIndex(where: { $0.id.uuidString == itemID }) {
            items[idx].incrementCount2()
            TrackerStore.saveItemsStatic(items)
        }
        return .result()
    }
}

struct DecrementCount2Intent: AppIntent {
    static var title: LocalizedStringResource = "Decrement Counter 2"
    
    @Parameter(title: "Item ID")
    var itemID: String
    
    init() {}
    
    init(itemID: String) {
        self.itemID = itemID
    }
    
    func perform() async throws -> some IntentResult {
        var items = TrackerStore.loadItemsStatic()
        if let idx = items.firstIndex(where: { $0.id.uuidString == itemID }) {
            items[idx].decrementCount2()
            TrackerStore.saveItemsStatic(items)
        }
        return .result()
    }
}

struct TrackerEntry: TimelineEntry {
    let date: Date
    let items: [TrackerItem]
}

struct TrackerTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> TrackerEntry {
        TrackerEntry(date: Date(), items: [
            TrackerItem(name: "Tracker", emoji: "📊", label1: "Done", label2: "Review")
        ])
    }
    
    func getSnapshot(in context: Context, completion: @escaping (TrackerEntry) -> Void) {
        if context.isPreview {
            completion(TrackerEntry(date: Date(), items: [
                TrackerItem(name: "Tracker", emoji: "📊", label1: "Done", label2: "Review")
            ]))
        } else {
            let items = WidgetDataReader.loadItems()
            completion(TrackerEntry(date: Date(), items: items))
        }
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<TrackerEntry>) -> Void) {
        let items = WidgetDataReader.loadItems()
        let entry = TrackerEntry(date: Date(), items: items)
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

struct TrackerWidgetEntryView: View {
    var entry: TrackerEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(items: entry.items)
        case .systemMedium:
            MediumWidgetView(items: entry.items)
        default:
            MediumWidgetView(items: entry.items)
        }
    }
}

struct SmallWidgetView: View {
    let items: [TrackerItem]
    
    var displayItems: [TrackerItem] {
        var result: [TrackerItem] = []
        for item in items {
            if result.count == 2 { break }
            result.append(item)
        }
        return result
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("📊")
                    .font(.system(size: 9))
                Text(shortDate())
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.secondary)
                Spacer()
            }
            
            if displayItems.isEmpty {
                Spacer()
                Text("Open app to\nset up widget")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                Spacer()
            } else {
                ForEach(displayItems) { item in
                    SmallItemCard(item: item)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(10)
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct SmallItemCard: View {
    let item: TrackerItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 3) {
                Text(item.emoji)
                    .font(.system(size: 10))
                Text(item.name)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)
                Spacer()
            }
            
            HStack(spacing: 4) {
                Button(intent: DecrementCount1Intent(itemID: item.id.uuidString)) {
                    Image(systemName: "minus")
                        .font(.system(size: 7, weight: .bold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                
                Text("\(item.todayCount1)")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.green)
                
                Button(intent: IncrementCount1Intent(itemID: item.id.uuidString)) {
                    Image(systemName: "plus")
                        .font(.system(size: 7, weight: .bold))
                        .foregroundStyle(.green)
                }
                .buttonStyle(.plain)
                
                if item.showSecondCounter {
                    Text("·")
                        .font(.system(size: 8))
                        .foregroundStyle(.tertiary)
                    
                    Button(intent: DecrementCount2Intent(itemID: item.id.uuidString)) {
                        Image(systemName: "minus")
                            .font(.system(size: 7, weight: .bold))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    
                    Text("\(item.todayCount2)")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.orange)
                    
                    Button(intent: IncrementCount2Intent(itemID: item.id.uuidString)) {
                        Image(systemName: "plus")
                            .font(.system(size: 7, weight: .bold))
                            .foregroundStyle(.orange)
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
                
                Text("\(item.totalCount1)")
                    .font(.system(size: 8))
                    .foregroundStyle(.blue.opacity(0.7))
            }
        }
        .padding(6)
        .background(Color.primary.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

struct MediumWidgetView: View {
    let items: [TrackerItem]
    
    var displayItems: [TrackerItem] {
        var result: [TrackerItem] = []
        for item in items {
            if result.count == 4 { break }
            result.append(item)
        }
        return result
    }
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Text("📊 Tracker")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(fullDate())
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.tertiary)
            }
            
            if displayItems.isEmpty {
                Spacer()
                Text("Open Tracker to choose widget items")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Spacer()
            } else {
                VStack(spacing: 3) {
                    HStack(spacing: 4) {
                        if displayItems.count > 0 {
                            MediumItemCard(item: displayItems[0])
                        }
                        if displayItems.count > 1 {
                            MediumItemCard(item: displayItems[1])
                        } else {
                            Spacer()
                        }
                    }
                    
                    if displayItems.count > 2 {
                        HStack(spacing: 4) {
                            MediumItemCard(item: displayItems[2])
                            if displayItems.count > 3 {
                                MediumItemCard(item: displayItems[3])
                            } else {
                                Spacer()
                            }
                        }
                    }
                }
            }
        }
        .padding(10)
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct MediumItemCard: View {
    let item: TrackerItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 3) {
                Text(item.emoji)
                    .font(.system(size: 10))
                Text(item.name)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)
                Spacer()
                Text("\(item.totalCount1)")
                    .font(.system(size: 8, weight: .medium, design: .rounded))
                    .foregroundStyle(.blue.opacity(0.6))
            }
            
            HStack(spacing: 3) {
                Text(String(item.label1.prefix(1)))
                    .font(.system(size: 7))
                    .foregroundStyle(.secondary)
                
                Button(intent: DecrementCount1Intent(itemID: item.id.uuidString)) {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary.opacity(0.6))
                }
                .buttonStyle(.plain)
                
                Text("\(item.todayCount1)")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.green)
                
                Button(intent: IncrementCount1Intent(itemID: item.id.uuidString)) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.green)
                }
                .buttonStyle(.plain)
                
                if item.showSecondCounter {
                    Spacer(minLength: 2)
                    
                    Text(String(item.label2.prefix(1)))
                        .font(.system(size: 7))
                        .foregroundStyle(.secondary)
                    
                    Button(intent: DecrementCount2Intent(itemID: item.id.uuidString)) {
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary.opacity(0.6))
                    }
                    .buttonStyle(.plain)
                    
                    Text("\(item.todayCount2)")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(.orange)
                    
                    Button(intent: IncrementCount2Intent(itemID: item.id.uuidString)) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(.orange)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            HStack(spacing: 2) {
                Text("Y:")
                    .font(.system(size: 7))
                    .foregroundStyle(.tertiary)
                Text("\(item.yesterdayCount1)")
                    .font(.system(size: 7, weight: .medium))
                    .foregroundStyle(.green.opacity(0.6))
                if item.showSecondCounter {
                    Text("/\(item.yesterdayCount2)")
                        .font(.system(size: 7, weight: .medium))
                        .foregroundStyle(.orange.opacity(0.6))
                }
            }
        }
        .padding(6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.primary.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

func shortDate() -> String {
    let f = DateFormatter()
    f.dateFormat = "MMM d"
    return f.string(from: Date())
}

func fullDate() -> String {
    let f = DateFormatter()
    f.dateFormat = "EEE, MMM d"
    return f.string(from: Date())
}

@main
struct TrackerWidget: Widget {
    let kind: String = "TrackerWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TrackerTimelineProvider()) { entry in
            TrackerWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Tracker")
        .description("Track your daily progress at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
