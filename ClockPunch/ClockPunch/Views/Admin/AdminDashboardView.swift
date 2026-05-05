import SwiftUI
import SwiftData

struct AdminDashboardView: View {
    @Query private var employees: [Employee]
    @Query(filter: #Predicate<TimeEntry> { $0.clockOutTime == nil })
    private var activeEntries: [TimeEntry]
    @Query(filter: #Predicate<PTORequest> { $0.statusRawValue == "pending" })
    private var pendingPTO: [PTORequest]
    @State private var overtimeCalculator = OvertimeCalculator()

    private var activeEmployeeCount: Int {
        activeEntries.compactMap { $0.employee?.id }.reduce(into: Set<UUID>()) { $0.insert($1) }.count
    }

    private var highHoursEmployees: [(employee: Employee, hours: Double)] {
        let calendar = Calendar.current
        guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start else { return [] }
        return employees.compactMap { emp in
            let weekEntries = emp.timeEntries.filter { $0.clockInTime >= weekStart && $0.clockOutTime != nil }
            let total = weekEntries.reduce(0.0) { $0 + $1.workedHours }
            return total >= 35 ? (emp, total) : nil
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    teamOverview
                    activeEmployees
                    overtimeAlerts
                    pendingPTOSection
                }
                .padding()
            }
            .navigationTitle("Admin")
        }
    }

    private var teamOverview: some View {
        VStack(spacing: 12) {
            Text("Team Overview")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 12) {
                AdminStatCard(title: "Total", value: "\(employees.filter { $0.isActive }.count)", icon: "person.3.fill", color: .blue)
                AdminStatCard(title: "Active", value: "\(activeEmployeeCount)", icon: "clock.fill", color: .green)
                AdminStatCard(title: "PTO Pending", value: "\(pendingPTO.count)", icon: "sun.max.fill", color: .orange)
            }
        }
    }

    private var activeEmployees: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Currently Clocked In")
                .font(.headline)
            if activeEntries.isEmpty {
                Text("No one is clocked in")
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                ForEach(activeEntries) { entry in
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .foregroundStyle(.green)
                        VStack(alignment: .leading) {
                            Text(entry.employee?.name ?? "Unknown")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("Since \(entry.clockInTime, style: .time)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if entry.isOnBreak {
                            Text("On Break")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.orange)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var overtimeAlerts: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Overtime Alerts")
                .font(.headline)
            if highHoursEmployees.isEmpty {
                Text("No overtime alerts")
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                ForEach(highHoursEmployees, id: \.employee.id) { item in
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                        Text(item.employee.name)
                            .font(.subheadline)
                        Spacer()
                        Text(String(format: "%.1f h", item.hours))
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(.orange)
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var pendingPTOSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Pending PTO Requests")
                .font(.headline)
            if pendingPTO.isEmpty {
                Text("No pending requests")
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                ForEach(pendingPTO) { request in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(request.employee?.name ?? "Unknown")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("\(request.type.rawValue) - \(request.startDate, format: .dateTime.month().day())")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("Approve") {
                            request.status = .approved
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .tint(.green)
                        Button("Deny") {
                            request.status = .denied
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .tint(.red)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct AdminStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.title)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
