//
//  WidgetPickerView.swift
//  Tracker
//
//  Created by Vishwas B S on 03/05/26.
//

import SwiftUI

struct WidgetPickerView: View {
    @EnvironmentObject var store: TrackerStore
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Widget Items")
                        .font(.title2.bold())
                    Text("Choose up to 4 trackers for your widget")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Done") { dismiss() }
                    .buttonStyle(.borderedProminent)
            }
            
            HStack(spacing: 8) {
                ForEach(0..<4, id: \.self) { index in
                    let wItems = store.widgetItems
                    if index < wItems.count {
                        HStack(spacing: 4) {
                            Text(wItems[index].emoji).font(.caption)
                            Text(wItems[index].name).font(.caption2).lineLimit(1)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.15))
                        .clipShape(Capsule())
                    } else {
                        HStack(spacing: 4) {
                            Image(systemName: "plus").font(.caption2)
                            Text("Empty").font(.caption2)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.1))
                        .clipShape(Capsule())
                        .foregroundStyle(.secondary)
                    }
                }
            }
            
            Divider()
            
            if store.items.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Text("No trackers yet").font(.headline).foregroundStyle(.secondary)
                    Spacer()
                }
            } else {
                ScrollView {
                    VStack(spacing: 6) {
                        ForEach(store.items) { item in
                            HStack(spacing: 12) {
                                Button(action: { store.toggleWidget(for: item.id) }) {
                                    Image(systemName: item.isSelectedForWidget
                                          ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(item.isSelectedForWidget ? .blue : .secondary)
                                }
                                .buttonStyle(.plain)
                                .disabled(!item.isSelectedForWidget && store.widgetSlotsFilled >= 4)
                                
                                Text(item.emoji).font(.title3)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name).font(.headline)
                                    HStack(spacing: 8) {
                                        Text("\(item.label1): \(item.todayCount1)").font(.caption2)
                                        if item.showSecondCounter {
                                            Text("\(item.label2): \(item.todayCount2)").font(.caption2)
                                        }
                                    }
                                    .foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                                
                                if item.isSelectedForWidget {
                                    Text("ON WIDGET")
                                        .font(.system(size: 8, weight: .bold))
                                        .foregroundStyle(.blue)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.blue.opacity(0.1))
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(10)
                            .background(item.isSelectedForWidget ? Color.blue.opacity(0.05) : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(item.isSelectedForWidget
                                            ? Color.blue.opacity(0.3)
                                            : Color.gray.opacity(0.1), lineWidth: 1)
                            )
                        }
                    }
                }
            }
        }
        .padding(24)
        .frame(width: 500, height: 450)
    }
}
