import SwiftData
import Foundation

@Model
final class TimeEntry {
    @Attribute(.unique) var id: UUID
    var clockInTime: Date
    var clockOutTime: Date?
    var breakStartTime: Date?
    var breakEndTime: Date?
    var latitude: Double
    var longitude: Double
    var clockOutLatitude: Double?
    var clockOutLongitude: Double?
    var isOvertime: Bool
    var isApproved: Bool
    var notes: String

    var employee: Employee?
    var geofenceZone: GeofenceZone?

    var workedHours: Double {
        guard let clockOut = clockOutTime else { return 0 }
        var total = clockOut.timeIntervalSince(clockInTime) / 3600
        if let breakStart = breakStartTime, let breakEnd = breakEndTime {
            total -= breakEnd.timeIntervalSince(breakStart) / 3600
        }
        return max(0, total)
    }

    var isOnBreak: Bool {
        breakStartTime != nil && breakEndTime == nil
    }

    var isActive: Bool {
        clockOutTime == nil
    }

    init(clockInTime: Date, latitude: Double, longitude: Double) {
        self.id = UUID()
        self.clockInTime = clockInTime
        self.latitude = latitude
        self.longitude = longitude
        self.isOvertime = false
        self.isApproved = false
        self.notes = ""
    }
}
