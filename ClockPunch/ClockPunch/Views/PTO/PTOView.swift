import SwiftUI
import SwiftData

struct PTOView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<PTORequest> { $0.statusRawValue == "pending" }, sort: \PTORequest.submittedAt, order: .reverse)
    private var pendingRequests: [PTORequest]
    @Query(sort: \PTORequest.submittedAt, order: .reverse) private var allRequests: [PTORequest]
    @Query private var employees: [Employee]
    @State private var balanceManager = PTOBalanceManager()
    @State private var showNewRequest = false

    var body: some View {
        NavigationStack {
            List {
                balanceSection
                if !pendingRequests.isEmpty {
                    pendingSection
                }
                historySection
            }
            .navigationTitle("PTO")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showNewRequest = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showNewRequest) {
                NewPTORequestView(employees: employees)
            }
        }
    }

    private var balanceSection: some View {
        Section("Balance") {
            if let firstEmployee = employees.first {
                let balance = balanceManager.currentBalance(employee: firstEmployee, year: Calendar.current.component(.year, from: Date()), allRequests: allRequests)
                HStack(spacing: 16) {
                    BalanceItem(title: "Vacation", value: String(format: "%.1f h", balance.vacationRemaining), total: String(format: "/ %.1f h", balance.vacationAccrued), color: .green)
                    BalanceItem(title: "Sick Used", value: String(format: "%.1f h", balance.sickUsed), total: "", color: .orange)
                    BalanceItem(title: "Personal", value: String(format: "%.1f h", balance.personalUsed), total: "", color: .blue)
                }
            } else {
                Text("No employee data")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var pendingSection: some View {
        Section("Pending Approval") {
            ForEach(pendingRequests) { request in
                PTORow(request: request)
            }
        }
    }

    private var historySection: some View {
        Section("History") {
            let historyRequests = allRequests.filter { $0.status != .pending }
            if historyRequests.isEmpty {
                Text("No PTO history")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(historyRequests) { request in
                    PTORow(request: request)
                }
            }
        }
    }
}

struct BalanceItem: View {
    let title: String
    let value: String
    let total: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 2) {
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(color)
                if !total.isEmpty {
                    Text(total)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct PTORow: View {
    let request: PTORequest

    private var statusColor: Color {
        switch request.status {
        case .approved: return .green
        case .denied: return .red
        case .pending: return .orange
        }
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(request.type.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text("\(request.startDate.formatted(.dateTime.month().day())) - \(request.endDate.formatted(.dateTime.month().day()))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(String(format: "%.1f hours", request.totalHours))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(request.status.rawValue.capitalized)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(statusColor)
                .clipShape(Capsule())
        }
        .padding(.vertical, 4)
    }
}

struct NewPTORequestView: View {
    let employees: [Employee]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var selectedType: PTOType = .vacation
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var reason = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Request Type") {
                    Picker("Type", selection: $selectedType) {
                        ForEach(PTOType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("Dates") {
                    DatePicker("Start", selection: $startDate, displayedComponents: .date)
                    DatePicker("End", selection: $endDate, in: startDate..., displayedComponents: .date)
                }
                Section("Details") {
                    TextField("Reason (optional)", text: $reason, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("New PTO Request")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Submit") { submitRequest() }
                }
            }
        }
    }

    private func submitRequest() {
        let request = PTORequest(type: selectedType, startDate: startDate, endDate: endDate, reason: reason)
        if let employee = employees.first {
            request.employee = employee
        }
        modelContext.insert(request)
        dismiss()
    }
}
