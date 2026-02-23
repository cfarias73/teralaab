package com.teralab.core

object AnalysisEngine {

    // Main analysis function
    fun run(sample: SampleInput, env: EnvironmentalData, imageAdj: ImageAdjustment?): AnalysisResult {

        // 1. Initial base values from API
        var clay = env.clayPercentage
        var sand = env.sandPercentage

        // 2. Apply Image Adjustment (±5% absolute max)
        if (imageAdj != null) {
            if (imageAdj.estimatedTexture == TextureEstimate.FINE) {
                clay = (clay + 3).coerceAtMost(100.0)
                sand = (sand - 3).coerceAtLeast(0.0)
            } else if (imageAdj.estimatedTexture == TextureEstimate.COARSE) {
                sand = (sand + 3).coerceAtMost(100.0)
                clay = (clay - 3).coerceAtLeast(0.0)
            }
        }

        // 3. Classification of Texture (Base)
        val texture = classifyTexture(clay, sand)

        // 4. Hydraulic Parameters
        var effectiveOM = env.organicMatterPercentage ?: 2.0
        if (imageAdj?.organicMatterPresent == true) {
            effectiveOM = effectiveOM.coerceAtLeast(5.0) // Tierra rica visualmente -> Min 5.0% MO
        }

        // θFC mejorado (Saxton-Rawls simplified)
        var thetaFC = 0.18 + (0.0025 * clay) + (0.012 * effectiveOM)
        thetaFC = thetaFC.coerceIn(0.20, 0.48)

        // θWP mejorado
        var thetaWP = 0.08 + (0.0015 * clay)
        thetaWP = thetaWP.coerceIn(0.08, 0.32)

        // RAW (mm) = (θFC - θWP) × profundidad(mm)
        val depthMM = sample.depthCM * 10
        val rawMM = (thetaFC - thetaWP) * depthMM

        // 5. Water Balance (30d)
        val balance = env.precipitation30d - env.evapotranspiration30d
        val balanceClass = classifyBalance(balance)

        // 6. Risks
        val compaction = calculateCompaction(clay, env.precipitation7d, env.bulkDensity)
        val leaching = calculateLeaching(sand, env.precipitation30d, env.slope)

        // 7. Rule Engine
        // Verificamos si la materia orgánica es suficiente (visual o por API > 3.5%)
        val hasEnoughOM = (imageAdj?.organicMatterPresent == true) || ((env.organicMatterPercentage ?: 0.0) > 3.5)

        val generalRecs = RuleEngine.generateGeneral(
            raw = rawMM,
            balance = balance,
            compaction = compaction,
            leaching = leaching,
            organicMatterPresent = hasEnoughOM
        )

        var cropRecs: List<Recommendation>? = null
        if (!sample.cropType.isNullOrEmpty()) {
            cropRecs = RuleEngine.generateCropSpecific(
                crop = sample.cropType,
                raw = rawMM,
                balance = balance
            )
        }

        // 8. Confidence Score
        val confidence = calculateConfidence(
            climaCompleto = true, // Assuming success if we got here
            sueloCompleto = true,
            elevacionDisponible = true,
            imagenProcesada = imageAdj != null,
            moDisponible = env.organicMatterPercentage != null
        )

        // 9. Premium Calculations
        val (ssi, breakdown) = calculateSSI(
            balance = balance,
            raw = rawMM,
            compaction = compaction,
            leaching = leaching,
            clay = clay,
            sand = sand
        )

        // 10. Forecast (14d Projection)
        // Simplified projection: assume consistent weather trend
        val dailyBalance = balance / 30.0
        val projectedBalance14 = balance + (dailyBalance * 14.0)
        val forecast = HydricForecast(
            deficitProbability = if (projectedBalance14 < 0) 0.62 else 0.15, // Example logic
            saturationRisk = if (projectedBalance14 > 50) "High" else "Low",
            expectedBalance = projectedBalance14
        )

        // 11. Extended Diagnosis
        val extDiagnosis = ExtendedDiagnosis(
            hydricBehavior = if (balance < 0) "Negative trend indicating progressive moisture loss." else "Stable hydric retention with positive accumulation.",
            structuralStability = if (compaction == "High") "Compromised due to high density/clay interaction." else "Optimal structural integrity for root penetration.",
            nutrientMobility = if (leaching == "High") "Rapid vertical transport, risk of nitrate loss." else "Balanced retention within the root zone.",
            improvementPriority = if (rawMM < 40) "Increase effective water holding capacity (Organic Matter)." else "Monitor drainage to prevent saturation."
        )

        return AnalysisResult(
            texture = texture,
            rawMM = rawMM,
            waterBalanceMM = balance,
            balanceClassification = balanceClass,
            compactionRisk = compaction,
            leachingRisk = leaching,
            recommendationsGeneral = generalRecs,
            recommendationsCrop = cropRecs,
            confidenceScore = confidence,
            soilHealthIndex = ssi,
            breakdownSSI = breakdown,
            hydricForecast = forecast,
            extendedDiagnosis = extDiagnosis
        )
    }

    // MARK: - Premium Logic

    private fun calculateSSI(balance: Double, raw: Double, compaction: String, leaching: String, clay: Double, sand: Double): Pair<Double, SoilHealthBreakdown> {

        // 1. Hydraulic Stability (30%)
        val sHydraulic = when {
            balance < -60 -> 20.0
            balance < -30 -> 40.0
            balance < -10 -> 60.0
            balance <= 20 -> 85.0
            else -> 70.0 // Excess
        }

        // 2. Retention (25%)
        val sRetention = when {
            raw < 30 -> 30.0
            raw < 50 -> 55.0
            raw < 80 -> 80.0
            else -> 90.0
        }

        // 3. Compaction (20%)
        val sCompaction = when (compaction) {
            "High" -> 30.0
            "Medium" -> 60.0
            else -> 85.0
        }

        // 4. Leaching (15%)
        val sLeaching = when (leaching) {
            "High" -> 35.0
            "Medium" -> 65.0
            else -> 85.0
        }

        // 5. Texture Balance (10%)
        var sTexture = 100.0
        if (clay > 40) sTexture -= 25
        if (sand > 70) sTexture -= 30
        if (clay < 10) sTexture -= 20
        if (sand < 20) sTexture -= 15
        sTexture = sTexture.coerceIn(40.0, 95.0)

        // Weighted Sum
        val rawSSI = (sHydraulic * 0.30) +
                     (sRetention * 0.25) +
                     (sCompaction * 0.20) +
                     (sLeaching * 0.15) +
                     (sTexture * 0.10)

        val finalSSI = rawSSI.coerceIn(20.0, 95.0)

        val breakdown = SoilHealthBreakdown(
            totalScore = finalSSI,
            hydraulicScore = sHydraulic,
            retentionScore = sRetention,
            compactionScore = sCompaction,
            leachingScore = sLeaching,
            textureScore = sTexture
        )

        return Pair(finalSSI, breakdown)
    }

    // MARK: - Private Logic

    private fun classifyTexture(clay: Double, sand: Double): String {
        if (clay > 45) return "Clayey (Heavy)"
        if (clay > 27) return "Clay Loam"
        if (sand > 60) return "Sandy"
        if (sand > 45) return "Sandy Loam"
        return "Loam (Balanced)"
    }

    private fun classifyBalance(balance: Double): String {
        if (balance < -40) return "Severe deficit"
        if (balance < -10) return "Mild deficit"
        if (balance <= 20) return "Balanced"
        return "Water excess"
    }

    private fun calculateCompaction(clay: Double, rain7d: Double, bulkDensity: Double?): String {
        if (bulkDensity != null) {
            if (bulkDensity > 1.65) return "High"
            if (bulkDensity >= 1.55) return "Medium"
        }

        if (clay > 40 && rain7d > 50) return "High"
        if (clay >= 30 && rain7d > 35) return "Medium"

        return "Low"
    }

    private fun calculateLeaching(sand: Double, rain30d: Double, slope: Double): String {
        var score = 0
        if (sand > 60) score += 2
        if (rain30d > 80) score += 2
        if (slope > 8) score += 1

        return when (score) {
            4, 5 -> "High"
            2, 3 -> "Medium"
            else -> "Low"
        }
    }

    private fun calculateConfidence(
        climaCompleto: Bool,
        sueloCompleto: Bool,
        elevacionDisponible: Bool,
        imagenProcesada: Bool,
        moDisponible: Bool
    ): Double {
        var score = 0.5
        if (climaCompleto) score += 0.1
        if (sueloCompleto) score += 0.1
        if (elevacionDisponible) score += 0.1
        if (imagenProcesada) score += 0.05
        if (moDisponible) score += 0.05
        return score.coerceAtMost(0.90)
    }
}

// Helper for typealias in Kotlin if needed, or just standard Boolean
private typealias Bool = Boolean
