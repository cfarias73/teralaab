package com.teralab.ui.screens

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Divider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp

@Composable
fun SettingsScreen() {
    val context = LocalContext.current
    
    Box(modifier = Modifier.fillMaxSize()) {
        Column(modifier = Modifier.fillMaxSize().padding(16.dp)) {
            Text(
                "Settings",
                style = MaterialTheme.typography.titleLarge,
                modifier = Modifier.padding(bottom = 16.dp)
            )

            SettingsItem(title = "Privacy Policy") {
                val intent = Intent(Intent.ACTION_VIEW, Uri.parse("https://teralab.app/privacy"))
                context.startActivity(intent)
            }
            Divider()
            
            SettingsItem(title = "Terms of Use (EULA)") {
                 val intent = Intent(Intent.ACTION_VIEW, Uri.parse("https://teralab.app/terms"))
                 context.startActivity(intent)
            }
            Divider()

            SettingsItem(title = "Restore Purchases") {
                // TODO: Implement RevenueCat restore
            }
            Divider()
            
            SettingsItem(title = "Contact Support") {
                 val intent = Intent(Intent.ACTION_SENDTO).apply {
                     data = Uri.parse("mailto:support@teralab.app")
                 }
                 context.startActivity(intent)
            }
        }
    }
}

@Composable
fun SettingsItem(title: String, onClick: () -> Unit) {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .padding(16.dp)
    ) {
        Text(text = title, style = MaterialTheme.typography.bodyLarge)
    }
}
