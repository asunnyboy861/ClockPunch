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
| Push Notifications | Configured | Xcode project Signing & Capabilities |
| Background Modes - Location | Configured | Info.plist UIBackgroundModes + entitlements |
| In-App Purchase | Configured | Xcode project Signing & Capabilities |

## Manual Configuration Required

| Capability | Status | Steps |
|------------|--------|-------|
| iCloud (CloudKit) | Pending | 1. Open Xcode > Signing & Capabilities > + Capability > iCloud 2. Check CloudKit 3. Create CloudKit container: iCloud.com.zzoutuo.ClockPunch 4. Verify container in CloudKit Dashboard |

## Info.plist Entries Configured

| Key | Value | Purpose |
|-----|-------|---------|
| NSLocationWhenInUseUsageDescription | "ClockPunch needs your location to verify you are at the work site when clocking in." | Location permission prompt |
| NSLocationAlwaysAndWhenInUseUsageDescription | "ClockPunch needs your location to verify you are at the work site when clocking in and to provide geofence notifications." | Background location permission |
| UIBackgroundModes | ["location"] | Background location for geofence monitoring |

## Entitlements Configured

| Entitlement | Value | Purpose |
|-------------|-------|---------|
| com.apple.developer.in-app-payments | ["com.zzoutuo.ClockPunch.monthly", "com.zzoutuo.ClockPunch.yearly", "com.zzoutuo.ClockPunch.lifetime"] | StoreKit 2 IAP |

## No Configuration Needed
- Camera (not required for MVP)
- HealthKit (not applicable)
- Apple Watch (not in MVP)
- Siri (not in MVP)
- Sign in with Apple (using email-based auth for MVP)

## Verification
- Build succeeded: Yes (May 5, 2026)
- All entitlements correct: Yes
- Info.plist entries present: Yes
