//
//  EditItemView.swift
//  Tracker
//
//  Created by Vishwas B S on 04/05/26.
//

import SwiftUI

struct EditItemView: View {
    @ObservedObject var store: TrackerStore
    let item: TrackerItem
    @Environment(\.dismiss) var dismiss
    
    @State private var name: String = ""
    @State private var emoji: String = ""
    @State private var label1: String = ""
    @State private var label2: String = ""
    @State private var showSecond: Bool = true
    
    let emojiOptions: [String] = [
        "📊", "💻", "📚", "🏋️", "🎯",
        "✍️", "🧠", "🎨", "🎵", "📝",
        "⚡", "🔥", "💡", "🚀", "📈",
        "🏃", "🧩", "📖", "🛠️", "💼"
    ]
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Edit Tracker")
                .font(.title2.bold())
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Icon").font(.caption).foregroundStyle(.secondary)
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible()), count: 10),
                    spacing: 8
                ) {
                    ForEach(emojiOptions, id: \.self) { e in
                        Text(e)
                            .font(.title2)
                            .padding(4)
                            .background(emoji == e ? Color.blue.opacity(0.2) : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .onTapGesture { emoji = e }
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Name").font(.caption).foregroundStyle(.secondary)
                TextField("Tracker name", text: $name)
                    .textFieldStyle(.roundedBorder)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Counter Labels").font(.caption).foregroundStyle(.secondary)
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 4) {
                            Circle().fill(.green).frame(width: 8, height: 8)
                            Text("Primary").font(.caption2).foregroundStyle(.secondary)
                        }
                        TextField("e.g. Solved, Done, Pages...", text: $label1)
                            .textFieldStyle(.roundedBorder).font(.caption)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 4) {
                            Circle().fill(.orange).frame(width: 8, height: 8)
                            Text("Secondary").font(.caption2).foregroundStyle(.secondary)
                        }
                        TextField("e.g. Revised, Reviewed...", text: $label2)
                            .textFieldStyle(.roundedBorder).font(.caption)
                            .disabled(!showSecond)
                            .opacity(showSecond ? 1 : 0.4)
                    }
                }
            }
            
            Toggle(isOn: $showSecond) {
                HStack {
                    Text("Use two counters").font(.caption)
                    Text("(e.g. Solved + Revised)").font(.caption2).foregroundStyle(.secondary)
                }
            }
            
            GroupBox {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Preview").font(.caption2).foregroundStyle(.tertiary)
                    HStack {
                        Text(emoji).font(.title)
                        Text(name.isEmpty ? "Name" : name).font(.headline)
                        Spacer()
                    }
                    HStack(spacing: 12) {
                        HStack(spacing: 3) {
                            Circle().fill(.green).frame(width: 6, height: 6)
                            Text(label1.isEmpty ? "Counter 1" : label1).font(.caption2)
                        }
                        if showSecond {
                            HStack(spacing: 3) {
                                Circle().fill(.orange).frame(width: 6, height: 6)
                                Text(label2.isEmpty ? "Counter 2" : label2).font(.caption2)
                            }
                        }
                    }
                    .foregroundStyle(.secondary)
                }
                .padding(4)
            }
            
            HStack {
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save") {
                    if !name.isEmpty {
                        store.updateItem(
                            id: item.id,
                            name: name,
                            emoji: emoji,
                            label1: label1.isEmpty ? "Done" : label1,
                            label2: label2.isEmpty ? "Review" : label2,
                            showSecond: showSecond
                        )
                        dismiss()
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(width: 480)
        .onAppear {
            name = item.name
            emoji = item.emoji
            label1 = item.label1
            label2 = item.label2
            showSecond = item.showSecondCounter
        }
    }
}
