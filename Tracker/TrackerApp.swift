//
//  TrackerApp.swift
//  Tracker
//
//  Created by Vishwas B S on 03/05/26.
//

import SwiftUI

@main
struct TrackerApp: App {
    @StateObject private var store = TrackerStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .frame(minWidth: 600, minHeight: 650)
                .onAppear {
                    store.rolloverAll()
                }
        }
        .defaultSize(width: 700, height: 750)
    }
}
