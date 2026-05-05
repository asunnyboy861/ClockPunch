import SwiftUI
import SwiftData
import MapKit

struct EmployeeListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Employee> { $0.isActive }, sort: \Employee.name) private var employees: [Employee]
    @State private var showAddEmployee = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(employees) { employee in
                    NavigationLink {
                        EmployeeDetailView(employee: employee)
                    } label: {
                        EmployeeRow(employee: employee)
                    }
                }
            }
            .navigationTitle("Employees")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showAddEmployee = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddEmployee) {
                AddEmployeeView()
            }
        }
    }
}

struct EmployeeRow: View {
    let employee: Employee

    var body: some View {
        HStack {
            Image(systemName: "person.circle.fill")
                .font(.title2)
                .foregroundStyle(employee.role == .admin ? .blue : .green)
            VStack(alignment: .leading, spacing: 2) {
                Text(employee.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(employee.role.rawValue.capitalized)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(String(format: "$%.2f/hr", employee.hourlyRate))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct EmployeeDetailView: View {
    let employee: Employee
    @Environment(\.modelContext) private var modelContext
    @State private var showEditSheet = false

    var body: some View {
        List {
            Section("Info") {
                LabeledContent("Name", value: employee.name)
                LabeledContent("Email", value: employee.email)
                LabeledContent("Role", value: employee.role.rawValue.capitalized)
                LabeledContent("Hourly Rate", value: String(format: "$%.2f", employee.hourlyRate))
                LabeledContent("Overtime Rate", value: String(format: "$%.2f", employee.overtimeRate))
            }
            Section("Actions") {
                Button("Edit Employee") { showEditSheet = true }
                Button("Deactivate", role: .destructive) {
                    employee.isActive = false
                }
            }
        }
        .navigationTitle(employee.name)
        .sheet(isPresented: $showEditSheet) {
            EditEmployeeView(employee: employee)
        }
    }
}

struct AddEmployeeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var name = ""
    @State private var email = ""
    @State private var role: EmployeeRole = .employee
    @State private var hourlyRate = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Employee Details") {
                    TextField("Name", text: $name)
                    TextField("Email", text: $email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                    Picker("Role", selection: $role) {
                        ForEach(EmployeeRole.allCases, id: \.self) { r in
                            Text(r.rawValue.capitalized).tag(r)
                        }
                    }
                    TextField("Hourly Rate", text: $hourlyRate)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Add Employee")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { addEmployee() }
                        .disabled(name.isEmpty || email.isEmpty)
                }
            }
        }
    }

    private func addEmployee() {
        let employee = Employee(name: name, email: email, role: role, hourlyRate: Double(hourlyRate) ?? 0)
        modelContext.insert(employee)
        dismiss()
    }
}

struct EditEmployeeView: View {
    let employee: Employee
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var role: EmployeeRole = .employee
    @State private var hourlyRate: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Employee Details") {
                    TextField("Name", text: $name)
                    TextField("Email", text: $email)
                        .textInputAutocapitalization(.never)
                    Picker("Role", selection: $role) {
                        ForEach(EmployeeRole.allCases, id: \.self) { r in
                            Text(r.rawValue.capitalized).tag(r)
                        }
                    }
                    TextField("Hourly Rate", text: $hourlyRate)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Edit Employee")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveChanges() }
                }
            }
            .onAppear {
                name = employee.name
                email = employee.email
                role = employee.role
                hourlyRate = String(format: "%.2f", employee.hourlyRate)
            }
        }
    }

    private func saveChanges() {
        employee.name = name
        employee.email = email
        employee.role = role
        employee.hourlyRate = Double(hourlyRate) ?? employee.hourlyRate
        employee.overtimeRate = employee.hourlyRate * 1.5
        dismiss()
    }
}
