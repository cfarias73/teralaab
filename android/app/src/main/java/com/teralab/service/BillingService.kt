package com.teralab.service

import android.app.Activity
import android.util.Log
import com.revenuecat.purchases.CustomerInfo
import com.revenuecat.purchases.Package
import com.revenuecat.purchases.Purchases
import com.revenuecat.purchases.PurchasesError
import com.revenuecat.purchases.interfaces.ReceiveCustomerInfoCallback
import com.revenuecat.purchases.interfaces.ReceiveOfferingsCallback
import com.revenuecat.purchases.models.StoreProduct
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class BillingService @Inject constructor() {

    private val _isPro = MutableStateFlow(false)
    val isPro = _isPro.asStateFlow()

    private val _offerings = MutableStateFlow<List<Package>>(emptyList())
    val offerings = _offerings.asStateFlow()

    init {
        // Initial check
        refreshCustomerInfo()
        fetchOfferings()
    }

    fun refreshCustomerInfo() {
        Purchases.shared.getCustomerInfo(object : ReceiveCustomerInfoCallback {
            override fun onReceived(customerInfo: CustomerInfo) {
                updateProStatus(customerInfo)
            }

            override fun onError(error: PurchasesError) {
                Log.e("BillingService", "Error fetching customer info: $error")
            }
        })
    }
    
    fun fetchOfferings() {
        Purchases.shared.getOfferings(object : ReceiveOfferingsCallback {
            override fun onReceived(offerings: com.revenuecat.purchases.Offerings) {
                val current = offerings.current
                if (current != null) {
                    _offerings.value = current.availablePackages
                }
            }

            override fun onError(error: PurchasesError) {
                 Log.e("BillingService", "Error fetching offerings: $error")
            }
        })
    }

    private fun updateProStatus(customerInfo: CustomerInfo) {
        _isPro.value = customerInfo.entitlements["pro_access"]?.isActive == true
    }

    fun purchase(activity: Activity, packageToPurchase: Package, onSuccess: () -> Unit, onError: (String) -> Unit) {
        Purchases.shared.purchase(activity, packageToPurchase, onError = { error, userCancelled ->
            if (!userCancelled) {
                onError(error.message)
            }
        }, onSuccess = { transaction, customerInfo ->
            updateProStatus(customerInfo)
            onSuccess()
        })
    }
    
    fun restorePurchases(onSuccess: () -> Unit, onError: (String) -> Unit) {
        Purchases.shared.restorePurchases(onError = { error ->
             onError(error.message)
        }, onSuccess = { customerInfo ->
             updateProStatus(customerInfo)
             onSuccess()
        })
    }
}
