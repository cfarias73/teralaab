package com.teralab.core

object RuleEngine {

    fun generateGeneral(result: AnalysisResult, env: EnvironmentalData): List<Recommendation> {
        val list = mutableListOf<Recommendation>()

        // Water management
        when (result.balanceClassification) {
            "Deficit" -> list.add(Recommendation("Urgent Irrigation", "Increase irrigation frequency to compensate for the detected deficit of ${result.waterBalanceMM.toInt()}mm."))
            "Excess" -> list.add(Recommendation("Improve Drainage", "The water excess (${result.waterBalanceMM.toInt()}mm) requires monitoring drainage to avoid root suffocation."))
            else -> list.add(Recommendation("Optimal Hydration", "Maintain current irrigation levels as the water balance is optimal."))
        }

        // Texture-based
        if (result.texture.contains("Clayey")) {
            list.add(Recommendation("Compaction Care", "Heavy soils are prone to compaction. Avoid heavy machinery when soil is wet."))
        } else if (result.texture.contains("Sandy")) {
            list.add(Recommendation("Nutrient Retention", "Sandy soils leach quickly. Consider frequent, low-dose fertilization."))
        }

        return list
    }

    fun generateCropSpecific(crop: String, result: AnalysisResult, env: EnvironmentalData): List<Recommendation> {
        val list = mutableListOf<Recommendation>()
        val normalizedCrop = crop.lowercase().trim()

        when {
            normalizedCrop.contains("corn") || normalizedCrop.contains("maize") -> {
                if (result.soilHealthIndex < 60) {
                    list.add(Recommendation("Nitrogen Support", "SSI is below 60%. Corn requires nitrogen boost for early growth."))
                }
            }
            normalizedCrop.contains("wheat") -> {
                if (result.leachingRisk == "High") {
                    list.add(Recommendation("Fractional Fertilization", "High leaching risk for wheat. Split nitrogen application to minimize loss."))
                }
            }
            normalizedCrop.contains("olive") -> {
                if (result.compactionRisk == "High") {
                    list.add(Recommendation("No-Till Suggestion", "High compaction risk. Consider no-till management to preserve olive root health."))
                }
            }
            normalizedCrop.contains("vineyard") || normalizedCrop.contains("grape") -> {
                list.add(Recommendation("Moderate Stress", "Controlled water stress might improve grape quality in this soil type."))
            }
        }
        return list
    }
}
