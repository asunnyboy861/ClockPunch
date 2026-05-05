import SwiftUI
import SwiftData

struct TimesheetView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TimeEntry.clockInTime, order: .reverse) private var entries: [TimeEntry]
    @State private var selectedWeek = Date()
    @State private var showExportSheet = false
    @State private var overtimeCalculator = OvertimeCalculator()

    private var weekEntries: [TimeEntry] {
        let calendar = Calendar.current
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: selectedWeek) else { return [] }
        return entries.filter { entry in
            entry.clockInTime >= weekInterval.start && entry.clockInTime < weekInterval.end
        }
    }

    private var weekTotalHours: Double {
        weekEntries.reduce(0) { $0 + $1.workedHours }
    }

    private var weekOvertimeHours: Double {
        max(0, weekTotalHours - 40)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                weekNavigation
                weeklySummary
                Divider()
                entryList
            }
            .navigationTitle("Timesheet")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showExportSheet = true }) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .sheet(isPresented: $showExportSheet) {
                ExportSheet(entries: weekEntries, weekStart: selectedWeek)
            }
        }
    }

    private var weekNavigation: some View {
        HStack {
            Button(action: { changeWeek(-1) }) {
                Image(systemName: "chevron.left")
            }
            Spacer()
            Text(weekRangeString)
                .font(.headline)
            Spacer()
            Button(action: { changeWeek(1) }) {
                Image(systemName: "chevron.right")
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private var weeklySummary: some View {
        HStack(spacing: 16) {
            SummaryCard(title: "Total", value: String(format: "%.1f h", weekTotalHours), color: .blue)
            SummaryCard(title: "Regular", value: String(format: "%.1f h", weekTotalHours - weekOvertimeHours), color: .green)
            SummaryCard(title: "Overtime", value: String(format: "%.1f h", weekOvertimeHours), color: weekOvertimeHours > 0 ? .red : .gray)
        }
        .padding()
    }

    private var entryList: some View {
        List {
            ForEach(groupedByDay, id: \.0) { date, dayEntries in
                Section {
                    ForEach(dayEntries) { entry in
                        TimeEntryRow(entry: entry, overtimeCalculator: overtimeCalculator)
                    }
                } header: {
                    HStack {
                        Text(date.formatted(date: .abbreviated, time: .omitted))
                        Spacer()
                        let dayTotal = dayEntries.reduce(0.0) { $0 + $1.workedHours }
                        Text(String(format: "%.1f h", dayTotal))
                            .foregroundStyle(dayTotal > 8 ? .red : .secondary)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var groupedByDay: [(Date, [TimeEntry])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: weekEntries) { calendar.startOfDay(for: $0.clockInTime) }
        return grouped.sorted { $0.key > $1.key }
    }

    private var weekRangeString: String {
        let calendar = Calendar.current
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: selectedWeek) else { return "" }
        return "\(weekInterval.start.formatted(.dateTime.month(.abbreviated).day())) - \(weekInterval.end.formatted(.dateTime.month(.abbreviated).day()))"
    }

    private func changeWeek(_ direction: Int) {
        if let newWeek = Calendar.current.date(byAdding: .weekOfYear, value: direction, to: selectedWeek) {
            withAnimation { selectedWeek = newWeek }
        }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct TimeEntryRow: View {
    let entry: TimeEntry
    let overtimeCalculator: OvertimeCalculator

    private var timeRange: String {
        let clockIn = entry.clockInTime.formatted(date: .omitted, time: .shortened)
        let clockOut = entry.clockOutTime?.formatted(date: .omitted, time: .shortened) ?? "Now"
        return "\(clockIn) - \(clockOut)"
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(timeRange)
                    .font(.subheadline)
                if entry.isOnBreak {
                    Label("On Break", systemImage: "pause.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                if let zone = entry.geofenceZone {
                    Label(zone.name, systemImage: "location.fill")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "%.1f h", entry.workedHours))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(entry.isOvertime ? .red : .primary)
                if entry.isOvertime {
                    Text("OT")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct ExportSheet: View {
    let entries: [TimeEntry]
    let weekStart: Date
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Export Timesheet")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("\(weekStart.formatted(.dateTime.month().day())) - Week")
                    .foregroundStyle(.secondary)
                HStack(spacing: 20) {
                    exportButton(title: "CSV", icon: "doc.text") { exportCSV() }
                    exportButton(title: "PDF", icon: "doc.richtext") { exportPDF() }
                }
            }
            .padding()
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func exportButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 30))
                Text(title)
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func exportCSV() {
        var csv = "Date,Clock In,Clock Out,Hours,Location,Notes\n"
        for entry in entries {
            let date = entry.clockInTime.formatted(.dateTime.year().month().day())
            let clockIn = entry.clockInTime.formatted(date: .omitted, time: .shortened)
            let clockOut = entry.clockOutTime?.formatted(date: .omitted, time: .shortened) ?? ""
            csv += "\(date),\(clockIn),\(clockOut),\(String(format: "%.2f", entry.workedHours)),\(entry.geofenceZone?.name ?? ""),\(entry.notes)\n"
        }
        let activityVC = UIActivityViewController(activityItems: [csv], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
        dismiss()
    }

    private func exportPDF() {
        dismiss()
    }
}
