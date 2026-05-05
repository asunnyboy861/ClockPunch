import SwiftData
import Foundation

@Model
final class PTORequest {
    @Attribute(.unique) var id: UUID
    var typeRawValue: String
    var startDate: Date
    var endDate: Date
    var statusRawValue: String
    var reason: String
    var submittedAt: Date
    var reviewedAt: Date?

    var employee: Employee?

    var type: PTOType {
        get { PTOType(rawValue: typeRawValue) ?? .vacation }
        set { typeRawValue = newValue.rawValue }
    }

    var status: PTOStatus {
        get { PTOStatus(rawValue: statusRawValue) ?? .pending }
        set { statusRawValue = newValue.rawValue }
    }

    var totalHours: Double {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: startDate, to: endDate).day ?? 0
        return Double(max(1, days + 1)) * 8.0
    }

    init(type: PTOType, startDate: Date, endDate: Date, reason: String = "") {
        self.id = UUID()
        self.typeRawValue = type.rawValue
        self.startDate = startDate
        self.endDate = endDate
        self.statusRawValue = PTOStatus.pending.rawValue
        self.reason = reason
        self.submittedAt = Date()
    }
}

enum PTOType: String, Codable, CaseIterable {
    case vacation = "Vacation"
    case sick = "Sick Leave"
    case personal = "Personal"
    case unpaid = "Unpaid"
}

enum PTOStatus: String, Codable {
    case pending = "pending"
    case approved = "approved"
    case denied = "denied"
}
