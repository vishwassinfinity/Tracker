//
//  TrackerItem.swift
//  Tracker
//
//  Created by Vishwas B S on 03/05/26.
//

import Foundation

struct DailyLog: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var date: String
    var count1: Int
    var count2: Int
    
    var solved: Int { count1 }
    var revised: Int { count2 }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: DailyLog, rhs: DailyLog) -> Bool {
        lhs.id == rhs.id
    }
}

struct WeekDay: Identifiable {
    var id: String { date }
    var date: String
    var shortLabel: String
    var count1: Int
    var count2: Int
}

struct TrackerItem: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var emoji: String
    var label1: String = "Solved"
    var label2: String = "Revised"
    var showSecondCounter: Bool = true
    var totalCount1: Int = 0
    var totalCount2: Int = 0
    var todayCount1: Int = 0
    var todayCount2: Int = 0
    var yesterdayCount1: Int = 0
    var yesterdayCount2: Int = 0
    var lastUpdatedDate: String = ""
    var dailyLogs: [DailyLog] = []
    var isSelectedForWidget: Bool = false
    var createdDate: String = ""
    
    static var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }
    
    var todayString: String {
        TrackerItem.dateFormatter.string(from: Date())
    }
    
    var yesterdayString: String {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        return TrackerItem.dateFormatter.string(from: yesterday)
    }
    
    var totalDaysTracked: Int {
        if createdDate.isEmpty { return 1 }
        guard let start = TrackerItem.dateFormatter.date(from: createdDate) else { return 1 }
        let days = Calendar.current.dateComponents([.day], from: start, to: Date()).day ?? 0
        return max(days + 1, 1)
    }
    
    var avgCount1PerDay: Double {
        Double(totalCount1) / Double(totalDaysTracked)
    }
    
    var avgCount2PerDay: Double {
        Double(totalCount2) / Double(totalDaysTracked)
    }
    
    var thisWeekCount1: Int {
        last7DaysData().reduce(0) { $0 + $1.count1 }
    }
    
    var thisWeekCount2: Int {
        last7DaysData().reduce(0) { $0 + $1.count2 }
    }
    
    func last7DaysData() -> [WeekDay] {
        let calendar = Calendar.current
        let shortDayFormatter = DateFormatter()
        shortDayFormatter.dateFormat = "EEE"
        
        var result: [WeekDay] = []
        for i in (0..<7).reversed() {
            let date = calendar.date(byAdding: .day, value: -i, to: Date())!
            let dateStr = TrackerItem.dateFormatter.string(from: date)
            let shortLabel = shortDayFormatter.string(from: date)
            
            var c1 = 0
            var c2 = 0
            
            if dateStr == todayString {
                c1 = todayCount1
                c2 = todayCount2
            } else if let log = dailyLogs.first(where: { $0.date == dateStr }) {
                c1 = log.count1
                c2 = log.count2
            }
            
            result.append(WeekDay(date: dateStr, shortLabel: shortLabel, count1: c1, count2: c2))
        }
        return result
    }
    
    func last30DaysData() -> [DailyLog] {
        let calendar = Calendar.current
        var result: [DailyLog] = []
        for i in (0..<30).reversed() {
            let date = calendar.date(byAdding: .day, value: -i, to: Date())!
            let dateStr = TrackerItem.dateFormatter.string(from: date)
            
            var c1 = 0
            var c2 = 0
            
            if dateStr == todayString {
                c1 = todayCount1
                c2 = todayCount2
            } else if let log = dailyLogs.first(where: { $0.date == dateStr }) {
                c1 = log.count1
                c2 = log.count2
            }
            
            result.append(DailyLog(date: dateStr, count1: c1, count2: c2))
        }
        return result
    }
    
    var bestDay: DailyLog? {
        dailyLogs.max(by: { ($0.count1 + $0.count2) < ($1.count1 + $1.count2) })
    }
    
    var currentStreak: Int {
        let calendar = Calendar.current
        var streak = 0
        
        for i in 1...365 {
            let date = calendar.date(byAdding: .day, value: -i, to: Date())!
            let dateStr = TrackerItem.dateFormatter.string(from: date)
            
            if let log = dailyLogs.first(where: { $0.date == dateStr }),
               (log.count1 + log.count2) > 0 {
                streak += 1
            } else {
                break
            }
        }
        
        if (todayCount1 + todayCount2) > 0 {
            streak += 1
        }
        
        return streak
    }
    
    mutating func rolloverIfNeeded() {
        let today = todayString
        if lastUpdatedDate != today {
            if !lastUpdatedDate.isEmpty {
                yesterdayCount1 = todayCount1
                yesterdayCount2 = todayCount2
                
                if !dailyLogs.contains(where: { $0.date == lastUpdatedDate }) {
                    dailyLogs.append(DailyLog(
                        date: lastUpdatedDate,
                        count1: todayCount1,
                        count2: todayCount2
                    ))
                }
            }
            todayCount1 = 0
            todayCount2 = 0
            lastUpdatedDate = today
            
            if let yLog = dailyLogs.first(where: { $0.date == yesterdayString }) {
                yesterdayCount1 = yLog.count1
                yesterdayCount2 = yLog.count2
            } else {
                yesterdayCount1 = 0
                yesterdayCount2 = 0
            }
        }
    }
    
    mutating func incrementCount1() {
        rolloverIfNeeded()
        todayCount1 += 1
        totalCount1 += 1
    }
    
    mutating func decrementCount1() {
        rolloverIfNeeded()
        if todayCount1 > 0 {
            todayCount1 -= 1
            totalCount1 -= 1
        }
    }
    
    mutating func incrementCount2() {
        rolloverIfNeeded()
        todayCount2 += 1
        totalCount2 += 1
    }
    
    mutating func decrementCount2() {
        rolloverIfNeeded()
        if todayCount2 > 0 {
            todayCount2 -= 1
            totalCount2 -= 1
        }
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: TrackerItem, rhs: TrackerItem) -> Bool {
        lhs.id == rhs.id
    }
}
