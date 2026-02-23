package com.teralab

import android.app.Application
import com.revenuecat.purchases.LogLevel
import com.revenuecat.purchases.Purchases
import com.revenuecat.purchases.PurchasesConfiguration
import dagger.hilt.android.HiltAndroidApp

@HiltAndroidApp
class TeralabApp : Application() {
    override fun onCreate() {
        super.onCreate()
        
        Purchases.logLevel = LogLevel.DEBUG
        val configuration = PurchasesConfiguration.Builder(this, "goog_dXCoZUgZTqOotVBBeXPTTyvstJn")
            .build()
        Purchases.configure(configuration)
    }
}
