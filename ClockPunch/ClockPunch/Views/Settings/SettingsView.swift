import SwiftUI
import SwiftData

struct SettingsView: View {
    @State private var purchaseManager = PurchaseManager()
    @State private var showPaywall = false
    @AppStorage("overtimeState") private var overtimeState: String = "US"
    @AppStorage("employeeName") private var employeeName: String = ""

    var body: some View {
        NavigationStack {
            List {
                profileSection
                subscriptionSection
                overtimeSection
                policySection
                aboutSection
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showPaywall) {
                PaywallView(purchaseManager: purchaseManager)
            }
        }
    }

    private var profileSection: some View {
        Section("Profile") {
            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.secondary)
                TextField("Your Name", text: $employeeName)
                    .font(.headline)
            }
        }
    }

    private var subscriptionSection: some View {
        Section("Subscription") {
            HStack {
                Image(systemName: purchaseManager.isPro ? "checkmark.seal.fill" : "xmark.seal")
                    .foregroundStyle(purchaseManager.isPro ? .green : .secondary)
                VStack(alignment: .leading) {
                    Text(purchaseManager.isPro ? "Pro Plan" : "Free Plan")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(purchaseManager.isPro ? "All features unlocked" : "3 employees, 1 geofence")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if !purchaseManager.isPro {
                    Button("Upgrade") { showPaywall = true }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                }
            }
            Button("Restore Purchases") {
                Task { await purchaseManager.restorePurchases() }
            }
        }
    }

    private var overtimeSection: some View {
        Section("Overtime Rules") {
            Picker("State", selection: $overtimeState) {
                Text("Federal (FLSA)").tag("US")
                Text("California").tag("CA")
            }
            .pickerStyle(.menu)
        }
    }

    private var policySection: some View {
        Section("Legal") {
            Link(destination: URL(string: "https://asunnyboy861.github.io/ClockPunch/privacy")!) {
                Label("Privacy Policy", systemImage: "hand.raised")
            }
            Link(destination: URL(string: "https://asunnyboy861.github.io/ClockPunch/terms")!) {
                Label("Terms of Use", systemImage: "doc.text")
            }
            Link(destination: URL(string: "https://asunnyboy861.github.io/ClockPunch/support")!) {
                Label("Support", systemImage: "questionmark.circle")
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            HStack {
                Text("Version")
                Spacer()
                Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    .foregroundStyle(.secondary)
            }
            HStack {
                Text("Build")
                Spacer()
                Text(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
