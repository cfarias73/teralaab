package com.teralab.core

data class SampleInput(
    val depthCM: Double,
    val cropType: String? = null
)

data class EnvironmentalData(
    val clayPercentage: Double,
    val sandPercentage: Double,
    val precipitation7d: Double,
    val precipitation30d: Double,
    val evapotranspiration30d: Double,
    val organicMatterPercentage: Double? = null,
    val bulkDensity: Double? = null,
    val slope: Double = 0.0
)

data class ImageAdjustment(
    val estimatedTexture: TextureEstimate,
    val organicMatterPresent: Boolean
)

enum class TextureEstimate {
    FINE, COARSE, UNKNOWN
}

data class AnalysisResult(
    val texture: String,
    val rawMM: Double,
    val waterBalanceMM: Double,
    val balanceClassification: String,
    val compactionRisk: String,
    val leachingRisk: String,
    val recommendationsGeneral: List<Recommendation>,
    val recommendationsCrop: List<Recommendation>?,
    val confidenceScore: Double,
    val soilHealthIndex: Double,
    val breakdownSSI: SoilHealthBreakdown,
    val hydricForecast: HydricForecast,
    val extendedDiagnosis: ExtendedDiagnosis
)

data class Recommendation(
    val title: String,
    val description: String,
    val type: RecommendationType
)

enum class RecommendationType {
    GENERAL, SOIL_MANAGEMENT, IRRIGATION, WARNING
}

data class SoilHealthBreakdown(
    val totalScore: Double,
    val hydraulicScore: Double,
    val retentionScore: Double,
    val compactionScore: Double,
    val leachingScore: Double,
    val textureScore: Double
)

data class HydricForecast(
    val deficitProbability: Double,
    val saturationRisk: String,
    val expectedBalance: Double
)

data class ExtendedDiagnosis(
    val hydricBehavior: String,
    val structuralStability: String,
    val nutrientMobility: String,
    val improvementPriority: String
)
