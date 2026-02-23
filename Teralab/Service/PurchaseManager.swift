import Foundation
import RevenueCat
import SwiftUI

@Observable
class PurchaseManager {
    static let shared = PurchaseManager()
    
    var offerings: Offerings? = nil
    var isSubscribed: Bool = false
    var isLoading: Bool = false
    
    private init() {
        // Shared instance
    }
    
    func configure(withAPIKey apiKey: String) {
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: apiKey)
        updateCustomerStatus()
        fetchOfferings()
    }
    
    func fetchOfferings() {
        Purchases.shared.getOfferings { (offerings, error) in
            if let offerings = offerings {
                self.offerings = offerings
            }
        }
    }
    
    func updateCustomerStatus() {
        Purchases.shared.getCustomerInfo { (customerInfo, error) in
            self.isSubscribed = customerInfo?.entitlements["pro_access"]?.isActive ?? false
        }
    }
    
    func purchase(package: Package) async throws -> Bool {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let result = try await Purchases.shared.purchase(package: package)
            if result.customerInfo.entitlements["pro_access"]?.isActive == true {
                isSubscribed = true
                return true
            }
            return false
        } catch {
            print("Purchase failed: \(error.localizedDescription)")
            throw error
        }
    }
    
    func restorePurchases() async throws {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let customerInfo = try await Purchases.shared.restorePurchases()
            isSubscribed = customerInfo.entitlements["pro_access"]?.isActive ?? false
        } catch {
            print("Restore failed: \(error.localizedDescription)")
            throw error
        }
    }
}
