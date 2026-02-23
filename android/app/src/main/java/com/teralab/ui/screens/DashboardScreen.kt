package com.teralab.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.navigation.NavController
import com.teralab.ui.navigation.Screen

@Composable
fun DashboardScreen(navController: NavController) {
    Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center,
            modifier = Modifier.padding(16.dp)
        ) {
            Text(text = "Teralab Dashboard", style = MaterialTheme.typography.headlineMedium)
            Text(text = "Soil Health & Insights", style = MaterialTheme.typography.bodyMedium)
            
            Button(
                modifier = Modifier.padding(top = 32.dp),
                onClick = { navController.navigate(Screen.ImageSelection.route) }
            ) {
                Text(text = "Start New Analysis")
            }
        }
    }
}
