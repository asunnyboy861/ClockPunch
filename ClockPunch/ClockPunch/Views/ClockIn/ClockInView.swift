import SwiftUI
import SwiftData
import CoreLocation

struct ClockInView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<TimeEntry> { $0.clockOutTime == nil }, sort: \TimeEntry.clockInTime, order: .reverse)
    private var activeEntries: [TimeEntry]
    @Query private var zones: [GeofenceZone]
    @State private var geofenceManager = GeofenceManager()
    @State private var showGeofenceAlert = false
    @State private var clockInTime: Date?

    private var currentEntry: TimeEntry? { activeEntries.first }
    private var isClockedIn: Bool { currentEntry != nil }

    var body: some View {
        VStack(spacing: 24) {
            statusHeader
            Spacer()
            clockButton
            if isClockedIn {
                breakButton
            }
            Spacer()
            statsCards
        }
        .padding()
        .onAppear {
            geofenceManager.requestAuthorization()
            geofenceManager.startMonitoring(zones: zones)
        }
        .alert("Outside Work Zone", isPresented: $showGeofenceAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("You must be within the work area to clock in. Please move closer to your work location.")
        }
    }

    private var statusHeader: some View {
        VStack(spacing: 8) {
            HStack {
                Circle()
                    .fill(isClockedIn ? Color.green : Color.gray)
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle()
                            .fill(isClockedIn ? Color.green : Color.clear)
                            .frame(width: 20, height: 20)
                            .opacity(0.3)
                            .scaleEffect(isClockedIn ? 1.5 : 1)
                            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: isClockedIn)
                    )
                Text(isClockedIn ? "CLOCKED IN" : "OFF CLOCK")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(isClockedIn ? .green : .secondary)
                Spacer()
                if geofenceManager.isInsideGeofence, let zone = geofenceManager.currentZone {
                    Label(zone.name, systemImage: "location.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                } else if !zones.isEmpty {
                    Label("Outside Zone", systemImage: "location.slash.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            if isClockedIn, let entry = currentEntry {
                Text("Since \(entry.clockInTime, style: .time)")
                    .font(.title2)
                    .fontWeight(.bold)
            }
        }
    }

    private var clockButton: some View {
        Button(action: handleClockAction) {
            ZStack {
                Circle()
                    .fill(isClockedIn ? Color.red.gradient : Color.green.gradient)
                    .frame(width: 200, height: 200)
                    .shadow(color: (isClockedIn ? Color.red : Color.green).opacity(0.3), radius: 20)
                VStack(spacing: 4) {
                    Image(systemName: isClockedIn ? "hand.raised.fill" : "hand.tap.fill")
                        .font(.system(size: 40))
                    Text(isClockedIn ? "CLOCK OUT" : "CLOCK IN")
                        .font(.title3)
                        .fontWeight(.bold)
                }
                .foregroundStyle(.white)
            }
        }
        .disabled(!isClockedIn && !geofenceManager.canClockIn && !zones.isEmpty)
        .opacity((!isClockedIn && !geofenceManager.canClockIn && !zones.isEmpty) ? 0.5 : 1.0)
        .sensoryFeedback(.impact(weight: .heavy), trigger: isClockedIn)
    }

    private var breakButton: some View {
        Button(action: handleBreak) {
            Label(
                currentEntry?.isOnBreak == true ? "End Break" : "Start Break",
                systemImage: currentEntry?.isOnBreak == true ? "play.fill" : "pause.fill"
            )
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.orange.gradient)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private var statsCards: some View {
        HStack(spacing: 16) {
            StatCard(title: "Today", value: todayHours, color: .blue)
            StatCard(title: "This Week", value: weekHours, color: .green)
        }
    }

    private var todayHours: String {
        let calendar = Calendar.current
        let todayEntries = activeEntries.filter { calendar.isDateInToday($0.clockInTime) }
        let totalHours = todayEntries.reduce(0.0) { entry, next in
            if let out = next.clockOutTime {
                return entry + out.timeIntervalSince(next.clockInTime) / 3600
            }
            return entry + Date().timeIntervalSince(next.clockInTime) / 3600
        }
        return String(format: "%.1fh", totalHours)
    }

    private var weekHours: String {
        let calendar = Calendar.current
        guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start else { return "0h" }
        let descriptor = FetchDescriptor<TimeEntry>(
            predicate: #Predicate { $0.clockInTime >= weekStart }
        )
        do {
            let entries = try modelContext.fetch(descriptor)
            let totalHours = entries.reduce(0.0) { total, entry in
                if let out = entry.clockOutTime {
                    return total + out.timeIntervalSince(entry.clockInTime) / 3600
                }
                return total + Date().timeIntervalSince(entry.clockInTime) / 3600
            }
            return String(format: "%.1fh", totalHours)
        } catch {
            return "0h"
        }
    }

    private func handleClockAction() {
        if isClockedIn {
            clockOut()
        } else {
            clockIn()
        }
    }

    private func clockIn() {
        if !zones.isEmpty && !geofenceManager.canClockIn {
            showGeofenceAlert = true
            return
        }
        let location = geofenceManager.lastLocation
        let entry = TimeEntry(
            clockInTime: Date(),
            latitude: location?.coordinate.latitude ?? 0,
            longitude: location?.coordinate.longitude ?? 0
        )
        entry.geofenceZone = geofenceManager.currentZone
        modelContext.insert(entry)
    }

    private func clockOut() {
        guard let entry = currentEntry else { return }
        entry.clockOutTime = Date()
        if let location = geofenceManager.lastLocation {
            entry.clockOutLatitude = location.coordinate.latitude
            entry.clockOutLongitude = location.coordinate.longitude
        }
        if entry.isOnBreak {
            entry.breakEndTime = Date()
        }
    }

    private func handleBreak() {
        guard let entry = currentEntry else { return }
        if entry.isOnBreak {
            entry.breakEndTime = Date()
        } else {
            entry.breakStartTime = Date()
        }
    }
}

struct StatCard: View {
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
