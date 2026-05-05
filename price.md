# Pricing Configuration

## Monetization Model: Subscription (IAP)

## Subscription Group
- **Group Name**: ClockPunch Pro
- **Group ID**: ClockPunchPro

## Subscription Tiers

### 1. Monthly Subscription
- **Reference Name**: Pro Monthly
- **Product ID**: `com.zzoutuo.ClockPunch.monthly`
- **Price**: $9.99 per month
- **Display Name**: Pro Monthly
- **Description**: Unlimited employees and geofences
- **Localization**: English (US)

### 2. Yearly Subscription
- **Reference Name**: Pro Yearly
- **Product ID**: `com.zzoutuo.ClockPunch.yearly`
- **Price**: $79.99 per year (33% savings vs monthly)
- **Display Name**: Pro Yearly
- **Description**: Best value - save 33% annually
- **Localization**: English (US)

### 3. Lifetime Purchase
- **Reference Name**: Lifetime Access
- **Product ID**: `com.zzoutuo.ClockPunch.lifetime`
- **Price**: $199.99 one-time
- **Display Name**: Lifetime Access
- **Description**: Pay once, use forever
- **Localization**: English (US)

## Free Tier
- **Max Employees**: 3
- **Max Geofences**: 1
- **Features**: Basic clock in/out, break tracking, weekly timesheet, basic overtime calculation

## Pro Features (All Subscription Tiers)
- Unlimited employees
- Unlimited geofences
- PTO management (vacation, sick, personal)
- Overtime alert notifications
- Multi-state overtime rules (including California)
- CSV/PDF export
- Admin dashboard
- Real-time GPS map
- Priority support (Yearly and Lifetime only)

## Free Trial
- **Duration**: 7 days
- **Type**: Free trial (auto-converts to paid)
- **Applies to**: Monthly and Yearly subscriptions only

## Policy Pages Required
- Support Page: Yes (Must include subscription management info)
- Privacy Policy: Yes
- Terms of Use: Yes (REQUIRED for subscription apps)

## Apple IAP Compliance Checklist
- [ ] Auto-renewal terms included in Terms
- [ ] Cancellation instructions included
- [ ] Pricing clearly stated
- [ ] Free trial terms included
- [ ] Restore purchases functionality implemented
