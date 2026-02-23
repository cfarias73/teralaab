import Foundation

struct AnalysisEngine {
    
    // MARK: - Gemini-Powered Analysis (Primary Path)
    
    static func runWithGemini(
        sample: SampleInput,
        climateData: (precip30: Double, precip7: Double, precip3d: Double, evap: Double, tempMax: Double, tempMin: Double),
        soilData: (clay: Double, sand: Double, silt: Double, om: Double?, bd: Double?),
        slope: Double
    ) async -> AnalysisResult {
        
        let gemini = GeminiService()
        
        do {
            let aiResponse = try await gemini.analyzeWithAI(
                imageData: sample.imageData,
                climateData: climateData,
                soilData: soilData,
                slope: slope,
                latitude: sample.latitude,
                longitude: sample.longitude,
                depthCM: sample.depthCM,
                cropType: sample.cropType
            )
            
            // Convert Gemini response → AnalysisResult
            return convertGeminiResponse(aiResponse, cropType: sample.cropType)
            
        } catch {
            print("⚠️ Gemini AI failed: \(error.localizedDescription). Falling back to mathematical model.")
            // Fallback to mathematical model
            let env = EnvironmentalData(
                precipitation30d: climateData.precip30,
                precipitation7d: climateData.precip7,
                evapotranspiration30d: climateData.evap,
                clayPercentage: soilData.clay,
                sandPercentage: soilData.sand,
                siltPercentage: soilData.silt,
                slope: slope,
                avgTemp: (climateData.tempMax + climateData.tempMin) / 2.0,
                organicMatterPercentage: soilData.om,
                bulkDensity: soilData.bd
            )
            var result = runMathModel(sample: sample, env: env)
            result.analysisSource = "mathematical"
            return result
        }
    }
    
    // MARK: - Convert Gemini Response to AnalysisResult
    
    private static func convertGeminiResponse(_ ai: GeminiAnalysisResponse, cropType: String?) -> AnalysisResult {
        // Convert recommendations
        let allRecs = ai.recommendations.map { rec in
            Recommendation(
                title: rec.title,
                description: rec.description,
                type: RecommendationType(rawValue: rec.type) ?? .general
            )
        }
        
        // Split into general and crop-specific
        let generalRecs = allRecs.isEmpty ? [Recommendation(title: "Analysis Complete", description: "AI analysis performed successfully.", type: .general)] : allRecs
        
        // Build SSI breakdown from the soilHealthIndex
        let ssi = ai.soilHealthIndex
        let breakdown = SoilHealthBreakdown(
            totalScore: ssi,
            hydraulicScore: ssi * 1.05,  // Slight variation for visual display
            retentionScore: ssi * 0.95,
            compactionScore: ssi * 1.02,
            leachingScore: ssi * 0.98,
            textureScore: ssi * 1.0
        )
        
        // Build hydric forecast
        let forecast: HydricForecast
        if let aiForecast = ai.hydricForecast {
            forecast = HydricForecast(
                deficitProbability: aiForecast.deficitProbability,
                saturationRisk: aiForecast.saturationRisk,
                expectedBalance: aiForecast.expectedBalance
            )
        } else {
            forecast = HydricForecast(deficitProbability: 0.3, saturationRisk: "Low", expectedBalance: ai.waterBalanceMM)
        }
        
        // Build extended diagnosis
        let extDiag: ExtendedDiagnosis
        if let aiDiag = ai.extendedDiagnosis {
            extDiag = ExtendedDiagnosis(
                hydricBehavior: aiDiag.hydricBehavior,
                structuralStability: aiDiag.structuralStability,
                nutrientMobility: aiDiag.nutrientMobility,
                improvementPriority: aiDiag.improvementPriority
            )
        } else {
            extDiag = ExtendedDiagnosis(
                hydricBehavior: "AI analysis completed.",
                structuralStability: "See recommendations for details.",
                nutrientMobility: "Based on texture and climate data.",
                improvementPriority: "Follow the priority recommendations above."
            )
        }
        
        return AnalysisResult(
            texture: ai.texture,
            rawMM: ai.rawMM,
            waterBalanceMM: ai.waterBalanceMM,
            balanceClassification: ai.balanceClassification,
            compactionRisk: ai.compactionRisk,
            leachingRisk: ai.leachingRisk,
            recommendationsGeneral: generalRecs,
            recommendationsCrop: nil,
            confidenceScore: ai.confidenceScore,
            soilHealthIndex: ssi,
            breakdownSSI: breakdown,
            hydricForecast: forecast,
            extendedDiagnosis: extDiag,
            estimatedPH: ai.estimatedPH,
            moistureState: ai.moistureState,
            organicMatterLevel: ai.organicMatterLevel,
            salinityRisk: ai.salinityRisk,
            erosionRisk: ai.erosionRisk,
            infiltrationRate: ai.infiltrationRate,
            biologicalActivity: ai.biologicalActivity,
            colorDescription: ai.colorDescription,
            structureType: ai.structureType,
            analysisSource: "gemini"
        )
    }
    
    // MARK: - Mathematical Model (Fallback)
    
    static func runMathModel(sample: SampleInput, env: EnvironmentalData) -> AnalysisResult {
        
        var clay = env.clayPercentage
        var sand = env.sandPercentage
        
        let texture = classifyTexture(clay: clay, sand: sand)
        
        var effectiveOM = env.organicMatterPercentage ?? 2.0
        
        // θFC (Saxton-Rawls simplified)
        var thetaFC = 0.18 + (0.0025 * clay) + (0.012 * effectiveOM)
        thetaFC = max(0.20, min(0.48, thetaFC))
        
        var thetaWP = 0.08 + (0.0015 * clay)
        thetaWP = max(0.08, min(0.32, thetaWP))
        
        let depthMM = sample.depthCM * 10
        let rawMM = (thetaFC - thetaWP) * depthMM
        
        let balance = env.precipitation30d - env.evapotranspiration30d
        let balanceClass = classifyBalance(balance)
        
        let compaction = calculateCompaction(clay: clay, rain7d: env.precipitation7d, bulkDensity: env.bulkDensity)
        let leaching = calculateLeaching(sand: sand, rain30d: env.precipitation30d, slope: env.slope)
        
        let hasEnoughOM = (env.organicMatterPercentage ?? 0 > 3.5)
        
        let generalRecs = RuleEngine.generateGeneral(
            raw: rawMM,
            balance: balance,
            compaction: compaction,
            leaching: leaching,
            organicMatterPresent: hasEnoughOM
        )
        
        var cropRecs: [Recommendation]? = nil
        if let crop = sample.cropType, !crop.isEmpty {
            cropRecs = RuleEngine.generateCropSpecific(
                crop: crop,
                raw: rawMM,
                balance: balance
            )
        }
        
        let confidence = calculateConfidence(
            climaCompleto: true,
            sueloCompleto: true,
            elevacionDisponible: true,
            imagenProcesada: sample.imageData != nil,
            moDisponible: env.organicMatterPercentage != nil
        )
        
        let (ssi, breakdown) = calculateSSI(
            balance: balance,
            raw: rawMM,
            compaction: compaction,
            leaching: leaching,
            clay: clay,
            sand: sand
        )
        
        let dailyBalance = balance / 30.0
        let projectedBalance14 = balance + (dailyBalance * 14.0)
        let forecast = HydricForecast(
            deficitProbability: projectedBalance14 < 0 ? 0.62 : 0.15,
            saturationRisk: projectedBalance14 > 50 ? "High" : "Low",
            expectedBalance: projectedBalance14
        )
        
        let extDiagnosis = ExtendedDiagnosis(
            hydricBehavior: balance < 0 ? "Negative trend indicating progressive moisture loss." : "Stable hydric retention with positive accumulation.",
            structuralStability: compaction == "High" ? "Compromised due to high density/clay interaction." : "Optimal structural integrity for root penetration.",
            nutrientMobility: leaching == "High" ? "Rapid vertical transport, risk of nitrate loss." : "Balanced retention within the root zone.",
            improvementPriority: rawMM < 40 ? "Increase effective water holding capacity (Organic Matter)." : "Monitor drainage to prevent saturation."
        )
        
        return AnalysisResult(
            texture: texture,
            rawMM: rawMM,
            waterBalanceMM: balance,
            balanceClassification: balanceClass,
            compactionRisk: compaction,
            leachingRisk: leaching,
            recommendationsGeneral: generalRecs,
            recommendationsCrop: cropRecs,
            confidenceScore: confidence,
            soilHealthIndex: ssi,
            breakdownSSI: breakdown,
            hydricForecast: forecast,
            extendedDiagnosis: extDiagnosis,
            analysisSource: "mathematical"
        )
    }
    
    // MARK: - Premium Logic
    
    private static func calculateSSI(balance: Double, raw: Double, compaction: String, leaching: String, clay: Double, sand: Double) -> (Double, SoilHealthBreakdown) {
        let sHydraulic: Double
        if balance < -60 { sHydraulic = 20 }
        else if balance < -30 { sHydraulic = 40 }
        else if balance < -10 { sHydraulic = 60 }
        else if balance <= 20 { sHydraulic = 85 }
        else { sHydraulic = 70 }
        
        let sRetention: Double
        if raw < 30 { sRetention = 30 }
        else if raw < 50 { sRetention = 55 }
        else if raw < 80 { sRetention = 80 }
        else { sRetention = 90 }
        
        let sCompaction: Double
        switch compaction {
        case "High": sCompaction = 30
        case "Medium": sCompaction = 60
        default: sCompaction = 85
        }
        
        let sLeaching: Double
        switch leaching {
        case "High": sLeaching = 35
        case "Medium": sLeaching = 65
        default: sLeaching = 85
        }
        
        var sTexture = 100.0
        if clay > 40 { sTexture -= 25 }
        if sand > 70 { sTexture -= 30 }
        if clay < 10 { sTexture -= 20 }
        if sand < 20 { sTexture -= 15 }
        sTexture = max(40, min(95, sTexture))
        
        let rawSSI = (sHydraulic * 0.30) +
                     (sRetention * 0.25) +
                     (sCompaction * 0.20) +
                     (sLeaching * 0.15) +
                     (sTexture * 0.10)
        
        let finalSSI = max(20, min(95, rawSSI))
        
        let breakdown = SoilHealthBreakdown(
            totalScore: finalSSI,
            hydraulicScore: sHydraulic,
            retentionScore: sRetention,
            compactionScore: sCompaction,
            leachingScore: sLeaching,
            textureScore: sTexture
        )
        
        return (finalSSI, breakdown)
    }
    
    // MARK: - Private Logic
    
    private static func classifyTexture(clay: Double, sand: Double) -> String {
        if clay > 45 { return "Clayey (Heavy)" }
        if clay > 27 { return "Clay Loam" }
        if sand > 60 { return "Sandy" }
        if sand > 45 { return "Sandy Loam" }
        return "Loam (Balanced)"
    }
    
    private static func classifyBalance(_ balance: Double) -> String {
        if balance < -40 { return "Severe deficit" }
        if balance < -10 { return "Mild deficit" }
        if balance <= 20 { return "Balanced" }
        return "Water excess"
    }
    
    private static func calculateCompaction(clay: Double, rain7d: Double, bulkDensity: Double?) -> String {
        if let bd = bulkDensity {
            if bd > 1.65 { return "High" }
            if bd >= 1.55 { return "Medium" }
        }
        if clay > 40 && rain7d > 50 { return "High" }
        if clay >= 30 && rain7d > 35 { return "Medium" }
        return "Low"
    }
    
    private static func calculateLeaching(sand: Double, rain30d: Double, slope: Double) -> String {
        var score = 0
        if sand > 60 { score += 2 }
        if rain30d > 80 { score += 2 }
        if slope > 8 { score += 1 }
        
        switch score {
        case 4, 5: return "High"
        case 2, 3: return "Medium"
        default: return "Low"
        }
    }
    
    private static func calculateConfidence(
        climaCompleto: Bool,
        sueloCompleto: Bool,
        elevacionDisponible: Bool,
        imagenProcesada: Bool,
        moDisponible: Bool
    ) -> Double {
        var score = 0.5
        if climaCompleto { score += 0.1 }
        if sueloCompleto { score += 0.1 }
        if elevacionDisponible { score += 0.1 }
        if imagenProcesada { score += 0.05 }
        if moDisponible { score += 0.05 }
        return min(0.90, score)
    }
}

// MARK: - Rule Engine (Fallback Recommendations)

struct RuleEngine {
    
    static func generateGeneral(raw: Double, balance: Double, compaction: String, leaching: String, organicMatterPresent: Bool) -> [Recommendation] {
        var recs: [Recommendation] = []
        
        if raw < 30 {
            if organicMatterPresent {
                recs.append(Recommendation(title: "Physical Optimization", description: "Soil has good organic matter, but mineral texture limits water reserve.", type: .soilManagement))
            } else {
                recs.append(Recommendation(title: "Low Retention", description: "Consider increasing organic matter to improve water retention.", type: .soilManagement))
            }
        }
        
        if balance < -20 {
            recs.append(Recommendation(title: "Stress Tendency", description: "Soil showing tendency towards water stress according to recent balance.", type: .warning))
        }
        
        if compaction == "High" {
            recs.append(Recommendation(title: "Compaction Risk", description: "High risk. Avoid traffic on excessively wet soil.", type: .warning))
        }
        
        if leaching == "High" {
            recs.append(Recommendation(title: "Nutrient Leaching", description: "Risk of nutrient loss due to leaching.", type: .warning))
        }
        
        if recs.isEmpty {
            recs.append(Recommendation(title: "Water Stability", description: "Soil shows minimal physical stressors.", type: .general))
        }
        
        return recs
    }
    
    static func generateCropSpecific(crop: String, raw: Double, balance: Double) -> [Recommendation] {
        var recs: [Recommendation] = []
        let cropName = crop.capitalized
        
        if raw < 40 {
            recs.append(Recommendation(title: "Critical Water Reserve", description: "Water holding capacity is critically low for \(cropName).", type: .warning))
        } else if raw < 60 {
            if cropName.contains("Corn") || cropName.contains("Maize") || cropName.contains("Wheat") || cropName.contains("Cotton") {
                recs.append(Recommendation(title: "Water Stress Risk", description: "Reserve is suboptimal for high-demand crop \(cropName).", type: .irrigation))
            } else {
                recs.append(Recommendation(title: "Monitor Moisture", description: "Reserve is moderate but should be monitored for \(cropName).", type: .general))
            }
        }
        
        if balance < -20 {
            recs.append(Recommendation(title: "Irrigation Required", description: "Negative balance indicates urgent need for irrigation.", type: .irrigation))
        } else if balance < 0 {
            recs.append(Recommendation(title: "Supplemental Water", description: "Slight deficit. Plan supplemental irrigation.", type: .irrigation))
        }
        
        if cropName.contains("Potato") || cropName.contains("Carrot") {
            recs.append(Recommendation(title: "Soil Aeration", description: "Ensure soil is loose for root expansion.", type: .soilManagement))
        }

        if recs.isEmpty {
            recs.append(Recommendation(title: "Standard Maintenance", description: "Conditions are currently within acceptable ranges for \(cropName).", type: .general))
        }
        
        return recs
    }
}
