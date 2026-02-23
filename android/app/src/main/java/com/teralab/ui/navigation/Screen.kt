package com.teralab.ui.navigation

sealed class Screen(val route: String) {
    object Dashboard : Screen("dashboard")
    object ImageSelection : Screen("image_selection")
    object AnalysisInput : Screen("analysis_input")
    object Results : Screen("results")
    object History : Screen("history")
    object Settings : Screen("settings")
}
