import SwiftUI
import StoreKit

struct PaywallView: View {
    let purchaseManager: PurchaseManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPlan: PlanType = .yearly
    @State private var isPurchasing = false

    enum PlanType: String, CaseIterable {
        case monthly
        case yearly
        case lifetime
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    featuresList
                    planSelector
                    subscribeButton
                    footerInfo
                }
                .padding()
            }
            .navigationTitle("Upgrade to Pro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "clock.badge.checkmark.fill")
                .font(.system(size: 50))
                .foregroundStyle(.green)
            Text("Unlock Everything")
                .font(.title)
                .fontWeight(.bold)
            Text("Unlimited employees, geofences, PTO, and more")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var featuresList: some View {
        VStack(alignment: .leading, spacing: 12) {
            FeatureRow(icon: "person.3.fill", title: "Unlimited Employees", subtitle: "No cap on team size")
            FeatureRow(icon: "location.circle.fill", title: "Unlimited Geofences", subtitle: "Multiple work sites")
            FeatureRow(icon: "sun.max.fill", title: "PTO Management", subtitle: "Vacation, sick, personal")
            FeatureRow(icon: "exclamationmark.triangle.fill", title: "Overtime Alerts", subtitle: "Never miss overtime")
            FeatureRow(icon: "doc.text.fill", title: "CSV & PDF Export", subtitle: "Easy payroll integration")
            FeatureRow(icon: "map.fill", title: "Real-time GPS Map", subtitle: "See your team on the map")
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var planSelector: some View {
        VStack(spacing: 12) {
            PlanCard(
                plan: .monthly,
                price: purchaseManager.monthlyProduct?.displayPrice ?? "$9.99",
                period: "/month",
                isSelected: selectedPlan == .monthly,
                badge: nil
            ) { selectedPlan = .monthly }

            PlanCard(
                plan: .yearly,
                price: purchaseManager.yearlyProduct?.displayPrice ?? "$79.99",
                period: "/year",
                isSelected: selectedPlan == .yearly,
                badge: "Save 33%"
            ) { selectedPlan = .yearly }

            PlanCard(
                plan: .lifetime,
                price: purchaseManager.lifetimeProduct?.displayPrice ?? "$199.99",
                period: "one-time",
                isSelected: selectedPlan == .lifetime,
                badge: "Best Value"
            ) { selectedPlan = .lifetime }
        }
    }

    private var subscribeButton: some View {
        Button(action: handlePurchase) {
            if isPurchasing {
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                Text(selectedPlan == .lifetime ? "Buy Now" : "Start Free Trial")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
        .background(Color.green.gradient)
        .foregroundStyle(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .disabled(isPurchasing)
    }

    private var footerInfo: some View {
        VStack(spacing: 8) {
            if selectedPlan != .lifetime {
                Text("7-day free trial, then auto-renews. Cancel anytime.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Text("Payment will be charged to your Apple ID account at confirmation of purchase. Subscription automatically renews unless it is canceled at least 24 hours before the end of the current period.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private func handlePurchase() {
        guard !isPurchasing else { return }
        isPurchasing = true
        Task {
            let product: Product? = switch selectedPlan {
            case .monthly: purchaseManager.monthlyProduct
            case .yearly: purchaseManager.yearlyProduct
            case .lifetime: purchaseManager.lifetimeProduct
            }
            if let product = product {
                let success = await purchaseManager.purchase(product)
                if success { dismiss() }
            }
            isPurchasing = false
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.green)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct PlanCard: View {
    let plan: PaywallView.PlanType
    let price: String
    let period: String
    let isSelected: Bool
    let badge: String?
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(plan.rawValue.capitalized)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        if let badge = badge {
                            Text(badge)
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.green)
                                .clipShape(Capsule())
                        }
                    }
                    HStack(spacing: 2) {
                        Text(price)
                            .font(.title3)
                            .fontWeight(.bold)
                        Text(period)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? .green : .secondary)
                    .font(.title2)
            }
            .padding()
            .background(isSelected ? Color.green.opacity(0.1) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.green : Color.secondary.opacity(0.3), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}
