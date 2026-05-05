import Foundation
import StoreKit

@Observable
final class PurchaseManager {
    var monthlyProduct: Product?
    var yearlyProduct: Product?
    var lifetimeProduct: Product?
    var purchasedProductIDs: Set<String> = []
    var isPro: Bool = false
    var isLoading: Bool = true

    private var transactionListener: Task<Void, Never>?

    static let monthlyID = "com.zzoutuo.ClockPunch.monthly"
    static let yearlyID = "com.zzoutuo.ClockPunch.yearly"
    static let lifetimeID = "com.zzoutuo.ClockPunch.lifetime"

    init() {
        transactionListener = listenForTransactions()
        Task {
            await loadProducts()
            await updatePurchasedProducts()
            isLoading = false
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    func loadProducts() async {
        do {
            let storeProducts = try await Product.products(for: [Self.monthlyID, Self.yearlyID, Self.lifetimeID])
            for product in storeProducts {
                switch product.id {
                case Self.monthlyID: monthlyProduct = product
                case Self.yearlyID: yearlyProduct = product
                case Self.lifetimeID: lifetimeProduct = product
                default: break
                }
            }
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    func purchase(_ product: Product) async -> Bool {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                purchasedProductIDs.insert(transaction.productID)
                updateProStatus()
                await transaction.finish()
                return true
            case .userCancelled, .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            print("Purchase failed: \(error)")
            return false
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
        } catch {
            print("Restore failed: \(error)")
        }
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                do {
                    let transaction = try Self.checkVerifiedStatic(result)
                    await MainActor.run {
                        self?.purchasedProductIDs.insert(transaction.productID)
                        self?.updateProStatus()
                    }
                    await transaction.finish()
                } catch {
                    print("Transaction verification failed: \(error)")
                }
            }
        }
    }

    private func updatePurchasedProducts() async {
        for productID in [Self.monthlyID, Self.yearlyID, Self.lifetimeID] {
            if await isPurchased(productID) {
                purchasedProductIDs.insert(productID)
            }
        }
        updateProStatus()
    }

    private func isPurchased(_ productID: String) async -> Bool {
        guard let result = await Transaction.currentEntitlement(for: productID) else { return false }
        do {
            let transaction = try checkVerified(result)
            return transaction.revocationDate == nil
        } catch {
            return false
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified: throw StoreError.failedVerification
        case .verified(let safe): return safe
        }
    }

    private static func checkVerifiedStatic<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified: throw StoreError.failedVerification
        case .verified(let safe): return safe
        }
    }

    private func updateProStatus() {
        isPro = !purchasedProductIDs.isEmpty
    }
}

enum StoreError: Error {
    case failedVerification
}
