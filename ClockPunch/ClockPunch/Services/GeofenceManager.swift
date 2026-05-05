import CoreLocation
import UserNotifications
import SwiftUI

@Observable
final class GeofenceManager: NSObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private var monitoredZones: [GeofenceZone] = []
    var isInsideGeofence: Bool = false
    var currentZone: GeofenceZone?
    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    var lastLocation: CLLocation?

    var canClockIn: Bool {
        guard authorizationStatus == .authorizedAlways || authorizationStatus == .authorizedWhenInUse else { return false }
        if let zone = currentZone, zone.enforceClockIn {
            return isInsideGeofence
        }
        if monitoredZones.isEmpty { return true }
        return isInsideGeofence
    }

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        locationManager.distanceFilter = 10
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = false
    }

    func requestAuthorization() {
        locationManager.requestAlwaysAuthorization()
    }

    func startMonitoring(zones: [GeofenceZone]) {
        locationManager.monitoredRegions.forEach { locationManager.stopMonitoring(for: $0) }
        monitoredZones = zones.filter { $0.isActive }
        monitoredZones.forEach { locationManager.startMonitoring(for: $0.clRegion) }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        lastLocation = location
        checkGeofenceStatus(location: location)
    }

    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        isInsideGeofence = true
        currentZone = monitoredZones.first { $0.id.uuidString == region.identifier }
        sendNotification(title: "You're at work", body: "Don't forget to clock in!")
    }

    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        isInsideGeofence = false
        if currentZone?.id.uuidString == region.identifier {
            currentZone = nil
        }
        sendNotification(title: "You've left work", body: "Did you clock out?")
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        if authorizationStatus == .authorizedAlways || authorizationStatus == .authorizedWhenInUse {
            locationManager.startUpdatingLocation()
        }
    }

    private func checkGeofenceStatus(location: CLLocation) {
        isInsideGeofence = false
        currentZone = nil
        for zone in monitoredZones {
            let zoneCenter = CLLocation(latitude: zone.latitude, longitude: zone.longitude)
            if location.distance(from: zoneCenter) <= zone.radius {
                isInsideGeofence = true
                currentZone = zone
                break
            }
        }
    }

    private func sendNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
