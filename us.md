# ClockPunch - iOS Development Guide

## Executive Summary

ClockPunch is a native iOS employee time tracking app designed for small businesses in the US market. It solves the core pain points of existing solutions: feature bloat, unreliable geofencing, manual overtime calculations, missing PTO management, and prohibitive pricing.

**Product Vision**: "The time clock that just works" - A dead-simple, GPS-verified punch clock with overtime, PTO, and timesheets built in. No scheduling, no HR modules, no recruitment tools - just clock in, clock out, done.

**Target Audience**: Small business owners (1-50 employees) in construction, field service, retail, and hospitality who need reliable time tracking without the complexity and cost of enterprise workforce platforms.

**Key Differentiators**:
1. **Enforced Geofencing** - Employees cannot clock in outside designated work zones (competitors make this optional)
2. **30-Second First Punch** - Zero setup friction for new users
3. **$9.99/month Unlimited Employees** - 80%+ cheaper than competitors
4. **Offline-First Architecture** - Works without network, syncs when connected
5. **Native iOS Experience** - SwiftUI, not a web wrapper like most competitors

## Competitive Analysis

| App | Strengths | Weaknesses | Our Advantage |
|-----|-----------|------------|---------------|
| ClockShark | GPS tracking, QuickBooks integration, job costing | $40/mo base + $9/user, geofencing not enforced, feature bloat | Enforced geofencing, $9.99/mo flat, simpler UX |
| Connecteam | Free for 10 users, all-in-one platform, geofencing | Feature overload, steep learning curve, complex setup | 30-second onboarding, only core features, no training needed |
| Homebase | Free basic plan, scheduling + payroll, 100K+ businesses | Per-location pricing adds up, PTO only on paid tiers, poor GPS | Flat pricing, PTO included in Pro, reliable GPS verification |
| Buddy Punch | 4.8 rating, facial recognition, forced geofencing | $19 base + $4.49/user, occasional tech issues | Lower price, native iOS performance, offline support |
| When I Work | Affordable per-user, scheduling focus | 69% bug reports, no GPS, limited overtime | Stable native app, GPS-verified, auto overtime calc |

## Apple Design Guidelines Compliance

- **HIG: Navigation**: Tab-based navigation with 4 primary tabs (Clock, Timesheet, PTO, Settings) following iOS standard patterns
- **HIG: Modality**: Geofence alerts use native UIAlertController, not custom overlays
- **HIG: Haptics**: UIImpactFeedbackGenerator on clock in/out button press
- **HIG: Dark Mode**: Full Light/Dark mode support using Asset Catalog colors
- **HIG: Accessibility**: VoiceOver labels on all interactive elements, Dynamic Type support
- **HIG: Location Services**: Always authorization with clear purpose strings in Info.plist
- **HIG: Background Modes**: Location updates for geofence monitoring when app is backgrounded
- **App Store Review 5.1.1**: Location data only collected during clock-in, never when off-clock
- **App Store Review 3.1.2**: Subscription terms clearly stated, auto-renewal disclosed, cancellation instructions provided

## Technical Architecture

- **Language**: Swift 5.9+
- **Framework**: SwiftUI (primary), UIKit (MapKit wrapper if needed)
- **Data**: SwiftData (local persistence) + CloudKit (cloud sync)
- **Location**: Core Location (geofencing, GPS tracking)
- **Notifications**: UserNotifications (local notifications for reminders/alerts)
- **Payments**: StoreKit 2 (in-app subscriptions)
- **Networking**: URLSession (feedback backend)
- **Logging**: OSLog (unified logging)
- **Minimum iOS**: 17.0
- **Architecture**: MVVM + UseCase pattern

## Module Structure

```
ClockPunch/
├── ClockPunchApp.swift
├── Views/
│   ├── ClockIn/
│   │   ├── ClockInView.swift
│   │   └── ClockInViewModel.swift
│   ├── Timesheet/
│   │   ├── TimesheetView.swift
│   │   └── TimesheetViewModel.swift
│   ├── PTO/
│   │   ├── PTOView.swift
│   │   ├── PTORequestView.swift
│   │   └── PTOViewModel.swift
│   ├── Admin/
│   │   ├── AdminDashboardView.swift
│   │   ├── EmployeeListView.swift
│   │   ├── GeofenceMapView.swift
│   │   └── AdminViewModel.swift
│   ├── Settings/
│   │   ├── SettingsView.swift
│   │   ├── PaywallView.swift
│   │   └── ContactSupportView.swift
│   └── Shared/
│       └── Components.swift
├── Models/
│   ├── Employee.swift
│   ├── TimeEntry.swift
│   ├── GeofenceZone.swift
│   ├── PTORequest.swift
│   └── OvertimeRule.swift
├── Services/
│   ├── GeofenceManager.swift
│   ├── OvertimeCalculator.swift
│   ├── PTOBalanceManager.swift
│   ├── PurchaseManager.swift
│   ├── NotificationManager.swift
│   └── NetworkMonitor.swift
└── Extensions/
    └── DateExtensions.swift
```

## Implementation Flow

1. Define SwiftData models (Employee, TimeEntry, GeofenceZone, PTORequest, OvertimeRule)
2. Implement GeofenceManager with Core Location (geofence monitoring, entry/exit notifications)
3. Build ClockInView with large punch button, status indicator, break tracking
4. Build TimesheetView with weekly overview, daily entries, overtime highlighting
5. Build PTOView with balance display, request submission, approval flow
6. Implement OvertimeCalculator with multi-state rules (US default + California)
7. Build AdminDashboardView with team overview, overtime alerts, PTO approvals
8. Implement PurchaseManager with StoreKit 2 (monthly, yearly, lifetime)
9. Build PaywallView with subscription tiers
10. Build SettingsView with policy links, contact support, restore purchases
11. Add CloudKit sync for team data sharing
12. Add CSV/PDF export for timesheets
13. Add local notifications for clock-in reminders and overtime alerts
14. Test on iPhone and iPad simulators

## UI/UX Design Specifications

- **Color Scheme**:
  - Primary Green: #34C759 (clocked in, active, normal)
  - Primary Red: #FF3B30 (clocked out, overtime warning, error)
  - Accent Orange: #FF9500 (break, pending approval, warning)
  - Info Blue: #007AFF (links, interactive elements)
  - Background Light: #FFFFFF / #F2F2F7
  - Background Dark: #000000 / #1C1C1E

- **Typography**: SF Pro system font, Dynamic Type support
  - Clock button text: .title3.bold
  - Status text: .caption.semibold
  - Section headers: .headline
  - Body text: .body

- **Layout**:
  - Large circular clock button: 200pt diameter with gradient fill and shadow
  - Tab bar: 4 tabs (Clock, Timesheet, PTO, Settings) for employees; 5 tabs for admins
  - Cards: Rounded corners (12pt), subtle shadows, grouped background
  - iPad: Max content width 720pt, centered layout
  - Safe area insets respected on all devices

- **Animations**:
  - Clock button press: Scale to 0.95 + haptic feedback
  - Status transition: Green-to-red gradient animation (0.3s)
  - Online indicator: Pulsing green dot (2s cycle)
  - Overtime warning: Orange/red blinking
  - Progress bar: Smooth fill animation

## Code Generation Rules

- Architecture: MVVM with @Observable (iOS 17+), no Combine
- Data: SwiftData primary, CloudKit sync
- Location: Core Location with Always authorization
- Notifications: UserNotifications, local first
- Offline: All data written to local SwiftData first, synced when network available
- Errors: Swift async/await + Result types
- Logging: OSLog unified logging
- No comments in code unless asked
- All SwiftData attributes must be optional or have default values
- All relationships must have inverse relationships
- iPad layout: .frame(maxWidth: 720).frame(maxWidth: .infinity) for ScrollView content
- Never use .tabViewStyle(.sidebarAdaptable)

## Build & Deployment Checklist

1. Verify Bundle ID: com.zzoutuo.ClockPunch
2. Verify Deployment Target: iOS 17.0
3. Configure Location Always usage description in Info.plist
4. Configure Location When In Use usage description in Info.plist
5. Enable Background Modes: Location updates
6. Enable Push Notifications capability
7. Enable iCloud capability with CloudKit
8. Enable In-App Purchase capability
9. Create StoreKit Configuration file for testing
10. Generate app icon (1024x1024)
11. Build and test on iPhone XS Max simulator
12. Build and test on iPad Pro 13-inch (M4) simulator
13. Verify Light/Dark mode on both devices
14. Verify VoiceOver accessibility
15. Push to GitHub repository
16. Deploy policy pages to GitHub Pages
