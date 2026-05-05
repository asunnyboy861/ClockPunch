# Capabilities Configuration

## Analysis
Based on operation guide analysis, the following capabilities are required:
- Location Services (geofencing, GPS tracking, background location) - "地理围栏", "GPS", "定位"
- Push Notifications (clock-in reminders, overtime alerts) - "通知", "提醒"
- iCloud/CloudKit (team data sync) - "同步", "iCloud", "CloudKit"
- In-App Purchase (subscription tiers) - "订阅", "月付", "年付", "会员", "premium"
- Background Modes (location updates for geofence monitoring) - "后台", "地理围栏"

## Auto-Configured Capabilities

| Capability | Status | Method |
|------------|--------|--------|
| Push Notifications | Pending | Xcode project configuration |
| Background Modes - Location | Pending | Info.plist + entitlements |
| In-App Purchase | Pending | Xcode project configuration |

## Manual Configuration Required

| Capability | Status | Steps |
|------------|--------|-------|
| iCloud (CloudKit) | Pending | 1. Open Xcode > Signing & Capabilities > + Capability > iCloud 2. Check CloudKit 3. Create CloudKit container: iCloud.com.zzoutuo.ClockPunch 4. Verify container in CloudKit Dashboard |
| Location Services | Pending | 1. Add NSLocationAlwaysAndWhenInUseUsageDescription to Info.plist: "ClockPunch needs your location to verify you are at the work site when clocking in and to provide geofence notifications." 2. Add NSLocationWhenInUseUsageDescription to Info.plist: "ClockPunch needs your location to verify you are at the work site when clocking in." 3. Add UIBackgroundModes with location to Info.plist |

## No Configuration Needed
- Camera (not required for MVP)
- HealthKit (not applicable)
- Apple Watch (not in MVP)
- Siri (not in MVP)
- Sign in with Apple (using email-based auth for MVP)

## Verification
- Build succeeded after configuration: Pending
- All entitlements correct: Pending
