import Foundation

struct OvertimeRule {
    var stateCode: String
    var dailyOvertimeThreshold: Double
    var weeklyOvertimeThreshold: Double
    var dailyDoubleTimeThreshold: Double
    var seventhDayOvertime: Bool
    var overtimeMultiplier: Double
    var doubleTimeMultiplier: Double

    static let `default` = OvertimeRule(
        stateCode: "US",
        dailyOvertimeThreshold: 8.0,
        weeklyOvertimeThreshold: 40.0,
        dailyDoubleTimeThreshold: 12.0,
        seventhDayOvertime: false,
        overtimeMultiplier: 1.5,
        doubleTimeMultiplier: 2.0
    )

    static let california = OvertimeRule(
        stateCode: "CA",
        dailyOvertimeThreshold: 8.0,
        weeklyOvertimeThreshold: 40.0,
        dailyDoubleTimeThreshold: 12.0,
        seventhDayOvertime: true,
        overtimeMultiplier: 1.5,
        doubleTimeMultiplier: 2.0
    )
}

struct OvertimeResult {
    let regularHours: Double
    let overtimeHours: Double
    let doubleTimeHours: Double

    var totalHours: Double { regularHours + overtimeHours + doubleTimeHours }
}
