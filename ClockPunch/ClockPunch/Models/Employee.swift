import SwiftData
import Foundation

@Model
final class Employee {
    @Attribute(.unique) var id: UUID
    var name: String
    var email: String
    var roleRawValue: String
    var hourlyRate: Double
    var overtimeRate: Double
    var maxWeeklyHours: Double
    var isActive: Bool
    var createdAt: Date

    @Relationship(deleteRule: .cascade) var timeEntries: [TimeEntry]
    @Relationship(deleteRule: .cascade) var ptoRequests: [PTORequest]
    @Relationship(deleteRule: .nullify) var assignedZones: [GeofenceZone]

    var role: EmployeeRole {
        get { EmployeeRole(rawValue: roleRawValue) ?? .employee }
        set { roleRawValue = newValue.rawValue }
    }

    init(name: String, email: String, role: EmployeeRole = .employee, hourlyRate: Double = 0) {
        self.id = UUID()
        self.name = name
        self.email = email
        self.roleRawValue = role.rawValue
        self.hourlyRate = hourlyRate
        self.overtimeRate = hourlyRate * 1.5
        self.maxWeeklyHours = 40.0
        self.isActive = true
        self.createdAt = Date()
        self.timeEntries = []
        self.ptoRequests = []
        self.assignedZones = []
    }
}

enum EmployeeRole: String, Codable, CaseIterable {
    case admin = "admin"
    case manager = "manager"
    case employee = "employee"
}
