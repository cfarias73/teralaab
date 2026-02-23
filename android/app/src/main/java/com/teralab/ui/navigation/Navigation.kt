package com.teralab.ui.navigation

import androidx.compose.runtime.Composable
import androidx.navigation.NamedNavArgument
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.teralab.ui.screens.DashboardScreen
import com.teralab.ui.screens.ImageSelectionScreen
import com.teralab.ui.screens.AnalysisInputScreen
import com.teralab.ui.screens.ResultsScreen
import com.teralab.ui.screens.HistoryScreen
import com.teralab.ui.screens.SettingsScreen

@Composable
fun Navigation() {
    val navController = rememberNavController()

    NavHost(navController = navController, startDestination = Screen.Dashboard.route) {
        composable(Screen.Dashboard.route) {
            DashboardScreen(navController = navController)
        }
        composable(Screen.ImageSelection.route) {
            ImageSelectionScreen(navController = navController)
        }
        composable(
            route = "${Screen.AnalysisInput.route}?imageUri={imageUri}",
            arguments = listOf(navArgument("imageUri") { type = NavType.StringType; nullable = true })
        ) { backStackEntry ->
            val imageUri = backStackEntry.arguments?.getString("imageUri")
            AnalysisInputScreen(navController = navController, imageUri = imageUri)
        }
        composable(
            route = "${Screen.Results.route}/{analysisId}",
            arguments = listOf(navArgument("analysisId") { type = NavType.StringType })
        ) {
            ResultsScreen()
        }
        composable(Screen.History.route) {
            HistoryScreen()
        }
        composable(Screen.Settings.route) {
            SettingsScreen()
        }
    }
}
