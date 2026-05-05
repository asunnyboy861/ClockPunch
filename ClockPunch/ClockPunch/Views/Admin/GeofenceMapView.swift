import SwiftUI
import SwiftData
import MapKit
import CoreLocation

struct GeofenceMapView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<GeofenceZone> { $0.isActive }) private var zones: [GeofenceZone]
    @State private var showAddZone = false
    @State private var cameraPosition: MapCameraPosition = .automatic

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Map(position: $cameraPosition) {
                    ForEach(zones) { zone in
                        Annotation(zone.name, coordinate: CLLocationCoordinate2D(latitude: zone.latitude, longitude: zone.longitude)) {
                            ZStack {
                                Circle()
                                    .fill(Color.green.opacity(0.2))
                                    .frame(width: 40, height: 40)
                                Image(systemName: "building.2.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                        MapCircle(center: CLLocationCoordinate2D(latitude: zone.latitude, longitude: zone.longitude), radius: zone.radius)
                            .foregroundStyle(.green.opacity(0.1))
                            .stroke(.green, lineWidth: 2)
                    }
                }
                .frame(height: 300)

                List {
                    ForEach(zones) { zone in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(zone.name)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Text("Radius: \(Int(zone.radius))m")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text("\(zone.employees.count) employees")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if zone.enforceClockIn {
                                Text("Enforced")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.green)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }
            .navigationTitle("Work Zones")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showAddZone = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddZone) {
                AddGeofenceZoneView()
            }
        }
    }
}

struct AddGeofenceZoneView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var name = ""
    @State private var latitude = ""
    @State private var longitude = ""
    @State private var radius = "150"
    @State private var enforceClockIn = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Zone Details") {
                    TextField("Zone Name", text: $name)
                    TextField("Latitude", text: $latitude)
                        .keyboardType(.decimalPad)
                    TextField("Longitude", text: $longitude)
                        .keyboardType(.decimalPad)
                    TextField("Radius (meters)", text: $radius)
                        .keyboardType(.numberPad)
                    Toggle("Enforce Clock-In", isOn: $enforceClockIn)
                }
                Section {
                    Button("Use Current Location") {
                        let manager = CLLocationManager()
                        if let location = manager.location {
                            latitude = String(format: "%.6f", location.coordinate.latitude)
                            longitude = String(format: "%.6f", location.coordinate.longitude)
                        }
                    }
                }
            }
            .navigationTitle("Add Work Zone")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { addZone() }
                        .disabled(name.isEmpty || latitude.isEmpty || longitude.isEmpty)
                }
            }
        }
    }

    private func addZone() {
        let zone = GeofenceZone(
            name: name,
            latitude: Double(latitude) ?? 0,
            longitude: Double(longitude) ?? 0,
            radius: Double(radius) ?? 150
        )
        zone.enforceClockIn = enforceClockIn
        modelContext.insert(zone)
        dismiss()
    }
}
