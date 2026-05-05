import SwiftUI
import SwiftData

@main
struct ClockPunchApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Employee.self, TimeEntry.self, GeofenceZone.self, PTORequest.self])
    }
}
