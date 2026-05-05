import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("isAdmin") private var isAdmin = false
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ClockInView()
                .tabItem {
                    Label("Clock", systemImage: "clock.fill")
                }
                .tag(0)

            TimesheetView()
                .tabItem {
                    Label("Timesheet", systemImage: "list.clipboard.fill")
                }
                .tag(1)

            PTOView()
                .tabItem {
                    Label("PTO", systemImage: "sun.max.fill")
                }
                .tag(2)

            if isAdmin {
                AdminDashboardView()
                    .tabItem {
                        Label("Admin", systemImage: "shield.fill")
                    }
                    .tag(3)
            }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(isAdmin ? 4 : 3)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Employee.self, TimeEntry.self, GeofenceZone.self, PTORequest.self], inMemory: true)
}
