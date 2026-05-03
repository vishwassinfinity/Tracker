//
//  DetailView.swift
//  Tracker
//
//  Created by Vishwas B S on 03/05/26.
//

import SwiftUI

struct DetailView: View {
    let itemID: UUID
    @EnvironmentObject var store: TrackerStore
    @State private var showAllHistory = false
    @State private var showEditSheet = false
    
    var item: TrackerItem? {
        store.items.first(where: { $0.id == itemID })
    }
    
    var body: some View {
        Group {
            if let item = item {
                ScrollView {
                    VStack(spacing: 20) {
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Text(item.emoji)
                                        .font(.system(size: 36))
                                    Text(item.name)
                                        .font(.title.bold())
                                }
                                HStack(spacing: 12) {
                                    Text("🔥 \(item.currentStreak) day streak")
                                        .font(.caption)
                                        .foregroundStyle(.orange)
                                    if !item.createdDate.isEmpty {
                                        Text("Since \(item.createdDate)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                HStack(spacing: 8) {
                                    HStack(spacing: 3) {
                                        Circle().fill(.green).frame(width: 6, height: 6)
                                        Text(item.label1).font(.caption2)
                                    }
                                    if item.showSecondCounter {
                                        HStack(spacing: 3) {
                                            Circle().fill(.orange).frame(width: 6, height: 6)
                                            Text(item.label2).font(.caption2)
                                        }
                                    }
                                }
                                .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            VStack(spacing: 8) {
                                Button(action: { showEditSheet = true }) {
                                    VStack(spacing: 2) {
                                        Image(systemName: "pencil.circle.fill")
                                            .font(.title3)
                                        Text("Edit")
                                            .font(.system(size: 8))
                                    }
                                    .foregroundStyle(.secondary)
                                    .padding(6)
                                    .background(Color.gray.opacity(0.1))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                                
                                Button(action: { store.toggleWidget(for: itemID) }) {
                                    VStack(spacing: 2) {
                                        Image(systemName: item.isSelectedForWidget
                                              ? "square.grid.2x2.fill"
                                              : "square.grid.2x2")
                                        .font(.title3)
                                        Text(item.isSelectedForWidget ? "On Widget" : "Widget")
                                            .font(.system(size: 8))
                                    }
                                    .foregroundStyle(item.isSelectedForWidget ? .blue : .secondary)
                                    .padding(6)
                                    .background(item.isSelectedForWidget
                                                ? Color.blue.opacity(0.1)
                                                : Color.gray.opacity(0.1))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        
                        GroupBox {
                            VStack(spacing: 16) {
                                HStack {
                                    Text("📅 Today")
                                        .font(.headline)
                                    Spacer()
                                    Text(item.todayString)
                                        .font(.caption.monospaced())
                                        .foregroundStyle(.secondary)
                                }
                                
                                if item.showSecondCounter {
                                    HStack(spacing: 20) {
                                        CounterControl(
                                            label: item.label1,
                                            value: item.todayCount1,
                                            color: .green,
                                            onIncrement: { store.incrementCount1(for: itemID) },
                                            onDecrement: { store.decrementCount1(for: itemID) }
                                        )
                                        Divider().frame(height: 70)
                                        CounterControl(
                                            label: item.label2,
                                            value: item.todayCount2,
                                            color: .orange,
                                            onIncrement: { store.incrementCount2(for: itemID) },
                                            onDecrement: { store.decrementCount2(for: itemID) }
                                        )
                                    }
                                } else {
                                    CounterControl(
                                        label: item.label1,
                                        value: item.todayCount1,
                                        color: .green,
                                        onIncrement: { store.incrementCount1(for: itemID) },
                                        onDecrement: { store.decrementCount1(for: itemID) }
                                    )
                                }
                            }
                            .padding(8)
                        }
                        
                        GroupBox {
                            HStack {
                                Label("Yesterday", systemImage: "arrow.uturn.backward")
                                    .font(.headline)
                                Spacer()
                                StatPill(label: item.label1, value: item.yesterdayCount1, color: .green)
                                if item.showSecondCounter {
                                    StatPill(label: item.label2, value: item.yesterdayCount2, color: .orange)
                                }
                            }
                            .padding(8)
                        }
                        
                        GroupBox {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("📊 This Week")
                                        .font(.headline)
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("\(item.thisWeekCount1 + item.thisWeekCount2) total")
                                            .font(.caption.bold())
                                        HStack(spacing: 6) {
                                            HStack(spacing: 2) {
                                                Circle().fill(.green).frame(width: 6, height: 6)
                                                Text("\(item.thisWeekCount1)").font(.caption2)
                                            }
                                            if item.showSecondCounter {
                                                HStack(spacing: 2) {
                                                    Circle().fill(.orange).frame(width: 6, height: 6)
                                                    Text("\(item.thisWeekCount2)").font(.caption2)
                                                }
                                            }
                                        }
                                        .foregroundStyle(.secondary)
                                    }
                                }
                                WeeklyBarChart(data: item.last7DaysData(), showSecond: item.showSecondCounter)
                            }
                            .padding(8)
                        }
                        
                        GroupBox {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("♾️ Lifetime")
                                    .font(.headline)
                                
                                if item.showSecondCounter {
                                    HStack(spacing: 12) {
                                        LifetimeStatCard(
                                            title: "Total \(item.label1)",
                                            value: "\(item.totalCount1)",
                                            subtitle: "avg \(String(format: "%.1f", item.avgCount1PerDay))/day",
                                            color: .blue
                                        )
                                        LifetimeStatCard(
                                            title: "Total \(item.label2)",
                                            value: "\(item.totalCount2)",
                                            subtitle: "avg \(String(format: "%.1f", item.avgCount2PerDay))/day",
                                            color: .purple
                                        )
                                        LifetimeStatCard(
                                            title: "Days Tracked",
                                            value: "\(item.totalDaysTracked)",
                                            subtitle: "\(item.dailyLogs.count) active",
                                            color: .cyan
                                        )
                                        LifetimeStatCard(
                                            title: "Best Day",
                                            value: item.bestDay.map { "\($0.count1 + $0.count2)" } ?? "—",
                                            subtitle: item.bestDay?.date ?? "—",
                                            color: .pink
                                        )
                                    }
                                } else {
                                    HStack(spacing: 12) {
                                        LifetimeStatCard(
                                            title: "Total \(item.label1)",
                                            value: "\(item.totalCount1)",
                                            subtitle: "avg \(String(format: "%.1f", item.avgCount1PerDay))/day",
                                            color: .blue
                                        )
                                        LifetimeStatCard(
                                            title: "Days Tracked",
                                            value: "\(item.totalDaysTracked)",
                                            subtitle: "\(item.dailyLogs.count) active",
                                            color: .cyan
                                        )
                                        LifetimeStatCard(
                                            title: "Best Day",
                                            value: item.bestDay.map { "\($0.count1)" } ?? "—",
                                            subtitle: item.bestDay?.date ?? "—",
                                            color: .pink
                                        )
                                    }
                                }
                            }
                            .padding(8)
                        }
                        
                        GroupBox {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("🗓️ Last 30 Days")
                                    .font(.headline)
                                HeatmapView(data: item.last30DaysData())
                            }
                            .padding(8)
                        }
                        
                        if !item.dailyLogs.isEmpty {
                            GroupBox {
                                VStack(alignment: .leading, spacing: 8) {
                                    Button(action: { showAllHistory.toggle() }) {
                                        HStack {
                                            Label("Full History (\(item.dailyLogs.count) days)",
                                                  systemImage: "calendar")
                                            .font(.headline)
                                            Spacer()
                                            Image(systemName: showAllHistory ? "chevron.up" : "chevron.down")
                                                .font(.caption)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                    
                                    if showAllHistory {
                                        Divider()
                                        ForEach(item.dailyLogs.sorted(by: { $0.date > $1.date })) { log in
                                            HStack {
                                                Text(log.date)
                                                    .font(.system(.caption, design: .monospaced))
                                                Spacer()
                                                StatPill(label: item.label1, value: log.count1, color: .green)
                                                if item.showSecondCounter {
                                                    StatPill(label: item.label2, value: log.count2, color: .orange)
                                                }
                                                let total = log.count1 + log.count2
                                                Text("\(total)")
                                                    .font(.caption2.bold())
                                                    .foregroundStyle(.secondary)
                                                    .frame(width: 30, alignment: .trailing)
                                            }
                                        }
                                    }
                                }
                                .padding(8)
                            }
                        }
                        
                        GroupBox {
                            Button(role: .destructive, action: {
                                store.deleteItem(id: itemID)
                            }) {
                                Label("Delete Tracker", systemImage: "trash")
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.plain)
                            .padding(8)
                        }
                    }
                    .padding(24)
                }
            } else {
                Text("Tracker not found").foregroundStyle(.secondary)
            }
        }
        .sheet(isPresented: $showEditSheet) {
            if let item = item {
                EditItemView(store: store, item: item)
            }
        }
    }
}

struct WeeklyBarChart: View {
    let data: [WeekDay]
    let showSecond: Bool
    
    var maxValue: Int {
        var m = 1
        for d in data {
            let total = d.count1 + d.count2
            if total > m { m = total }
        }
        return m
    }
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(data) { day in
                VStack(spacing: 4) {
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.1))
                            .frame(height: 80)
                        
                        VStack(spacing: 1) {
                            if showSecond && day.count2 > 0 {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.orange)
                                    .frame(height: barHeight(value: day.count2))
                            }
                            if day.count1 > 0 {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.green)
                                    .frame(height: barHeight(value: day.count1))
                            }
                        }
                    }
                    .frame(height: 80)
                    
                    Text("\(day.count1 + (showSecond ? day.count2 : 0))")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                    
                    Text(day.shortLabel)
                        .font(.system(size: 9))
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
    
    func barHeight(value: Int) -> CGFloat {
        let ratio = CGFloat(value) / CGFloat(maxValue)
        return max(ratio * 75, 2)
    }
}

struct LifetimeStatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(subtitle)
                .font(.system(size: 8))
                .foregroundStyle(.tertiary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct HeatmapView: View {
    let data: [DailyLog]
    
    var maxValue: Int {
        var m = 1
        for d in data {
            let total = d.count1 + d.count2
            if total > m { m = total }
        }
        return m
    }
    
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: 7), spacing: 3) {
            ForEach(data) { log in
                let total = log.count1 + log.count2
                let intensity = total > 0 ? (Double(total) / Double(maxValue)) : 0
                
                RoundedRectangle(cornerRadius: 3)
                    .fill(total > 0
                          ? Color.green.opacity(0.2 + intensity * 0.8)
                          : Color.gray.opacity(0.15))
                    .frame(height: 18)
                    .overlay {
                        if total > 0 {
                            Text("\(total)")
                                .font(.system(size: 7, weight: .bold))
                                .foregroundStyle(.white.opacity(0.9))
                        }
                    }
                    .help("\(log.date) — \(log.count1)/\(log.count2)")
            }
        }
    }
}

struct CounterControl: View {
    let label: String
    let value: Int
    let color: Color
    let onIncrement: () -> Void
    let onDecrement: () -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("\(value)")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            HStack(spacing: 16) {
                Button(action: onDecrement) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(value > 0 ? .secondary : .quaternary)
                }
                .buttonStyle(.plain)
                .disabled(value == 0)
                
                Button(action: onIncrement) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(color)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct StatPill: View {
    let label: String
    let value: Int
    let color: Color
    
    var body: some View {
        HStack(spacing: 3) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("\(value)")
                .font(.caption.bold())
                .foregroundStyle(color)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
    }
}
