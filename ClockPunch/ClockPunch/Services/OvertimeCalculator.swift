import Foundation

@Observable
final class OvertimeCalculator {
    var rule: OvertimeRule

    init(rule: OvertimeRule = .default) {
        self.rule = rule
    }

    func calculateOvertime(dailyHours: Double, weeklyTotalBefore: Double) -> OvertimeResult {
        var regularHours: Double = 0
        var overtimeHours: Double = 0
        var doubleTimeHours: Double = 0

        let dailyOT = max(0, dailyHours - rule.dailyOvertimeThreshold)
        let dailyDT = max(0, dailyHours - rule.dailyDoubleTimeThreshold)
        let weeklyRemaining = max(0, rule.weeklyOvertimeThreshold - weeklyTotalBefore)

        if dailyHours <= rule.dailyOvertimeThreshold {
            regularHours = min(dailyHours, weeklyRemaining)
            overtimeHours = max(0, dailyHours - weeklyRemaining)
        } else {
            regularHours = min(rule.dailyOvertimeThreshold, weeklyRemaining)
            overtimeHours = dailyOT - dailyDT
            doubleTimeHours = dailyDT
        }

        let weeklyOverflow = max(0, (weeklyTotalBefore + dailyHours) - rule.weeklyOvertimeThreshold)
        if weeklyOverflow > 0 && regularHours > weeklyOverflow {
            regularHours -= weeklyOverflow
            overtimeHours += weeklyOverflow
        }

        return OvertimeResult(
            regularHours: regularHours,
            overtimeHours: overtimeHours,
            doubleTimeHours: doubleTimeHours
        )
    }

    func weeklyTotal(for employee: Employee, weekStart: Date, entries: [TimeEntry]) -> Double {
        let calendar = Calendar.current
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart)!
        return entries
            .filter { $0.employee?.id == employee.id }
            .filter { $0.clockInTime >= weekStart && $0.clockInTime < weekEnd }
            .filter { $0.clockOutTime != nil }
            .reduce(0) { $0 + $1.workedHours }
    }

    func shouldAlertOvertime(weeklyTotal: Double) -> Bool {
        return weeklyTotal >= (rule.weeklyOvertimeThreshold - 5)
    }
}
