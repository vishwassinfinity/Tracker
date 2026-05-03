//
//  ContentView.swift
//  Tracker
//
//  Created by Vishwas B S on 03/05/26.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: TrackerStore
    @State private var showingAddSheet = false
    @State private var selectedItemID: UUID? = nil
    @State private var showWidgetPicker = false
    
    var body: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Tracker")
                            .font(.title.bold())
                        Text("\(store.items.count) items")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    
                    Button(action: { showWidgetPicker = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "square.grid.2x2")
                            Text("\(store.widgetSlotsFilled)/4")
                                .font(.caption.bold())
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .buttonStyle(.plain)
                }
                .padding()
                
                Divider()
                
                if store.items.isEmpty {
                    VStack(spacing: 12) {
                        Spacer()
                        Image(systemName: "tray")
                            .font(.system(size: 40))
                            .foregroundStyle(.secondary)
                        Text("No trackers yet")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        Text("Tap + to add something to track")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(store.items) { item in
                            SidebarRow(itemID: item.id)
                                .environmentObject(store)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedItemID = item.id
                                }
                        }
                        .onDelete(perform: { offsets in
                            store.deleteItem(at: offsets)
                        })
                    }
                    .listStyle(.sidebar)
                }
            }
            .frame(minWidth: 250)
            
        } detail: {
            if let id = selectedItemID,
               store.items.contains(where: { $0.id == id }) {
                DetailView(itemID: id)
                    .environmentObject(store)
                    .id(id)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "sidebar.left")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    Text("Select a tracker")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddItemView(store: store)
        }
        .sheet(isPresented: $showWidgetPicker) {
            WidgetPickerView()
                .environmentObject(store)
        }
    }
}

struct SidebarRow: View {
    let itemID: UUID
    @EnvironmentObject var store: TrackerStore
    
    var item: TrackerItem? {
        store.items.first(where: { $0.id == itemID })
    }
    
    var body: some View {
        if let item = item {
            HStack(spacing: 10) {
                Text(item.emoji)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(item.name)
                            .font(.headline)
                            .lineLimit(1)
                        if item.isSelectedForWidget {
                            Image(systemName: "square.grid.2x2.fill")
                                .font(.system(size: 8))
                                .foregroundStyle(.blue)
                        }
                    }
                    
                    HStack(spacing: 8) {
                        HStack(spacing: 2) {
                            Circle().fill(.green).frame(width: 6, height: 6)
                            Text("\(item.todayCount1)")
                                .font(.caption2.bold())
                        }
                        if item.showSecondCounter {
                            HStack(spacing: 2) {
                                Circle().fill(.orange).frame(width: 6, height: 6)
                                Text("\(item.todayCount2)")
                                    .font(.caption2.bold())
                            }
                        }
                        Text("·").foregroundStyle(.tertiary)
                        Text("🔥\(item.currentStreak)")
                            .font(.caption2)
                    }
                    .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(item.totalCount1)")
                        .font(.caption.bold())
                        .foregroundStyle(.blue)
                    Text("total")
                        .font(.system(size: 8))
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.vertical, 4)
        }
    }
}
