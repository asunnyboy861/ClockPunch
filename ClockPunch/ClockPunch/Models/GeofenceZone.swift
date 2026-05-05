import SwiftData
import CoreLocation
import Foundation

@Model
final class GeofenceZone {
    @Attribute(.unique) var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var radius: Double
    var isActive: Bool
    var enforceClockIn: Bool

    @Relationship(deleteRule: .nullify) var employees: [Employee]

    var clRegion: CLCircularRegion {
        let region = CLCircularRegion(
            center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
            radius: radius,
            identifier: id.uuidString
        )
        region.notifyOnEntry = true
        region.notifyOnExit = true
        return region
    }

    init(name: String, latitude: Double, longitude: Double, radius: Double = 150) {
        self.id = UUID()
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.isActive = true
        self.enforceClockIn = true
        self.employees = []
    }
}
