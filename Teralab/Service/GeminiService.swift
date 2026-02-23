import Foundation
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Gemini AI Analysis Service

public class GeminiService {
    
    private let apiKey = "AIzaSyCFubkbP4ZeonkK2H4kRtQlzFn98_dU2EA"
    private let endpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent"
    
    // MARK: - Main Analysis Function
    
    public func analyzeWithAI(
        imageData: Data?,
        climateData: (precip30: Double, precip7: Double, precip3d: Double, evap: Double, tempMax: Double, tempMin: Double),
        soilData: (clay: Double, sand: Double, silt: Double, om: Double?, bd: Double?),
        slope: Double,
        latitude: Double,
        longitude: Double,
        depthCM: Double,
        cropType: String?
    ) async throws -> GeminiAnalysisResponse {
        
        // 1. Build the context prompt with all geodata
        let contextPrompt = buildContextPrompt(
            climateData: climateData,
            soilData: soilData,
            slope: slope,
            latitude: latitude,
            longitude: longitude,
            depthCM: depthCM,
            cropType: cropType
        )
        
        // 2. Build the request body
        let requestBody = buildRequestBody(imageData: imageData, contextPrompt: contextPrompt)
        
        // 3. Make API call
        let url = URL(string: "\(endpoint)?key=\(apiKey)")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            let body = String(data: data, encoding: .utf8) ?? "No body"
            print("❌ Gemini API error (\(statusCode)): \(body)")
            throw GeminiError.apiError(statusCode)
        }
        
        // 4. Parse Gemini response
        return try parseGeminiResponse(data: data)
    }
    
    // MARK: - Prompt Engineering
    
    private func buildContextPrompt(
        climateData: (precip30: Double, precip7: Double, precip3d: Double, evap: Double, tempMax: Double, tempMin: Double),
        soilData: (clay: Double, sand: Double, silt: Double, om: Double?, bd: Double?),
        slope: Double,
        latitude: Double,
        longitude: Double,
        depthCM: Double,
        cropType: String?
    ) -> String {
        
        let cropInfo = cropType ?? "Not specified"
        let omInfo = soilData.om.map { String(format: "%.1f%%", $0) } ?? "Unknown"
        let bdInfo = soilData.bd.map { String(format: "%.2f g/cm³", $0) } ?? "Unknown"
        let balance = climateData.precip30 - climateData.evap
        
        return """
        You are an expert agronomist and soil scientist (edafologist) with 30 years of field experience. You are analyzing a soil sample using a combination of a photograph and environmental data from remote sensors.

        ## ENVIRONMENTAL CONTEXT (from remote APIs)
        
        ### Location
        - Coordinates: \(String(format: "%.4f", latitude))°, \(String(format: "%.4f", longitude))°
        - Terrain Slope: \(String(format: "%.1f", slope))%
        - Sampling Depth: \(depthCM) cm
        - Target Crop: \(cropInfo)
        
        ### Soil Baseline (SoilGrids - ISRIC historical data)
        - Clay: \(String(format: "%.1f", soilData.clay))%
        - Sand: \(String(format: "%.1f", soilData.sand))%
        - Silt: \(String(format: "%.1f", soilData.silt))%
        - Organic Carbon: \(omInfo)
        - Bulk Density: \(bdInfo)
        
        ### Climate (Open-Meteo - last 30 days)
        - Precipitation (30d): \(String(format: "%.1f", climateData.precip30)) mm
        - Precipitation (7d): \(String(format: "%.1f", climateData.precip7)) mm
        - Precipitation (3d): \(String(format: "%.1f", climateData.precip3d)) mm
        - Evapotranspiration (30d): \(String(format: "%.1f", climateData.evap)) mm
        - Water Balance: \(String(format: "%.1f", balance)) mm (\(balance > 0 ? "surplus" : "deficit"))
        - Max Temperature: \(String(format: "%.1f", climateData.tempMax))°C
        - Min Temperature: \(String(format: "%.1f", climateData.tempMin))°C
        
        ## CRITICAL INSTRUCTIONS
        
        1. **CROSS-VALIDATE**: Compare what you SEE in the photo with the SoilGrids data. If they conflict, PRIORITIZE the visual evidence because the photo is real-time and SoilGrids is historical averages.
        2. **Be specific**: Do NOT default to "Loam" unless you genuinely see balanced texture. Desert sand should be "Sandy", dark cracked soil should be "Clay" or "Clay Loam", etc.
        3. **Scientific basis**: Use Saxton-Rawls equations for hydraulic parameters, Liebig's Law for nutrient recommendations.
        4. **Practical recommendations**: Give actionable advice specific to the crop and location.
        
        ## REQUIRED OUTPUT FORMAT
        
        Respond ONLY with a valid JSON object. No markdown, no explanation. Just pure JSON with this exact structure:
        
        {
            "texture": "string (e.g., Sandy, Sandy Loam, Loam, Clay Loam, Silty Clay, Clay, Silty Loam)",
            "rawMM": number (Available Water Reserve in mm, calculated from texture and depth),
            "waterBalanceMM": number (30-day balance),
            "balanceClassification": "string (Severe deficit / Mild deficit / Balanced / Mild surplus / Water excess)",
            "compactionRisk": "string (Very Low / Low / Medium / High / Very High)",
            "leachingRisk": "string (Very Low / Low / Medium / High / Very High)",
            "confidenceScore": number (0.0 to 1.0, based on data quality and photo clarity),
            "soilHealthIndex": number (0 to 100),
            "estimatedPH": "string (e.g., '6.2 - 6.8 (Slightly Acidic)')",
            "moistureState": "string (Dry / Slightly Moist / Moist / Wet / Saturated)",
            "organicMatterLevel": "string (Very Low / Low / Medium / High / Very High)",
            "salinityRisk": "string (None / Low / Medium / High)",
            "erosionRisk": "string (e.g., 'Low - No visible signs' or 'High - Rill erosion detected')",
            "infiltrationRate": "string (e.g., 'Fast (>25 mm/hr)' or 'Slow (<5 mm/hr)')",
            "biologicalActivity": "string (e.g., 'Medium - Some root channels visible')",
            "colorDescription": "string (e.g., 'Dark brown (10YR 3/2) - Indicates high organic matter')",
            "structureType": "string (e.g., 'Granular' or 'Blocky' or 'Massive' or 'Single grain')",
            "recommendations": [
                {
                    "title": "string",
                    "description": "string (detailed, actionable, specific to the crop)",
                    "type": "string (irrigation / fertilization / soilManagement / warning / general)",
                    "priority": "string (critical / high / medium / low)"
                }
            ],
            "extendedDiagnosis": {
                "hydricBehavior": "string (2-3 sentences about water dynamics)",
                "structuralStability": "string (2-3 sentences about physical structure)",
                "nutrientMobility": "string (2-3 sentences about nutrient transport)",
                "improvementPriority": "string (the single most important action to take)"
            },
            "hydricForecast": {
                "deficitProbability": number (0.0 to 1.0),
                "saturationRisk": "string (Low / Medium / High)",
                "expectedBalance": number (projected 14-day balance in mm)
            }
        }
        """
    }
    
    // MARK: - Request Body Builder
    
    private func buildRequestBody(imageData: Data?, contextPrompt: String) -> [String: Any] {
        var parts: [[String: Any]] = []
        
        // Add the text prompt
        parts.append(["text": contextPrompt])
        
        // Add the image if available
        if let imageData = imageData {
            // Compress and resize image for efficiency
            let processedData = compressImage(imageData, maxSizeKB: 500)
            let base64Image = processedData.base64EncodedString()
            
            parts.append([
                "inline_data": [
                    "mime_type": "image/jpeg",
                    "data": base64Image
                ]
            ])
            
            parts.append(["text": "Analyze the soil sample in this photograph. Cross-validate what you see against the environmental data provided above."])
        } else {
            parts.append(["text": "No photograph was provided. Base your analysis ONLY on the environmental data above. Set confidenceScore lower (max 0.65) since there is no visual confirmation."])
        }
        
        return [
            "contents": [
                ["parts": parts]
            ],
            "generationConfig": [
                "temperature": 0.3,
                "maxOutputTokens": 2048,
                "responseMimeType": "application/json"
            ]
        ]
    }
    
    // MARK: - Response Parser
    
    private func parseGeminiResponse(data: Data) throws -> GeminiAnalysisResponse {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = json["candidates"] as? [[String: Any]],
              let firstCandidate = candidates.first,
              let content = firstCandidate["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]],
              let textPart = parts.first,
              let text = textPart["text"] as? String else {
            throw GeminiError.parsingError
        }
        
        // Clean the response text (remove markdown code blocks if present)
        var cleanText = text
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let jsonData = cleanText.data(using: .utf8) else {
            throw GeminiError.parsingError
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode(GeminiAnalysisResponse.self, from: jsonData)
    }
    
    // MARK: - Image Compression Helper
    
    private func compressImage(_ data: Data, maxSizeKB: Int) -> Data {
        #if canImport(UIKit)
        guard let image = UIImage(data: data) else { return data }
        
        // Resize to max 800px on longest side
        let maxDimension: CGFloat = 800
        let size = image.size
        let ratio = min(maxDimension / size.width, maxDimension / size.height)
        
        if ratio < 1.0 {
            let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
            UIGraphicsBeginImageContextWithOptions(newSize, true, 1.0)
            image.draw(in: CGRect(origin: .zero, size: newSize))
            let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            
            if let resizedData = resizedImage?.jpegData(compressionQuality: 0.7) {
                return resizedData
            }
        }
        
        // Just compress quality
        if let compressed = image.jpegData(compressionQuality: 0.6) {
            return compressed
        }
        #endif
        return data
    }
}

// MARK: - Gemini Response Model

public struct GeminiAnalysisResponse: Codable {
    public let texture: String
    public let rawMM: Double
    public let waterBalanceMM: Double
    public let balanceClassification: String
    public let compactionRisk: String
    public let leachingRisk: String
    public let confidenceScore: Double
    public let soilHealthIndex: Double
    public let estimatedPH: String?
    public let moistureState: String?
    public let organicMatterLevel: String?
    public let salinityRisk: String?
    public let erosionRisk: String?
    public let infiltrationRate: String?
    public let biologicalActivity: String?
    public let colorDescription: String?
    public let structureType: String?
    public let recommendations: [GeminiRecommendation]
    public let extendedDiagnosis: GeminiExtendedDiagnosis?
    public let hydricForecast: GeminiHydricForecast?
}

public struct GeminiRecommendation: Codable {
    public let title: String
    public let description: String
    public let type: String
    public let priority: String?
}

public struct GeminiExtendedDiagnosis: Codable {
    public let hydricBehavior: String
    public let structuralStability: String
    public let nutrientMobility: String
    public let improvementPriority: String
}

public struct GeminiHydricForecast: Codable {
    public let deficitProbability: Double
    public let saturationRisk: String
    public let expectedBalance: Double
}

// MARK: - Errors

enum GeminiError: Error, LocalizedError {
    case apiError(Int)
    case parsingError
    case noResponse
    
    var errorDescription: String? {
        switch self {
        case .apiError(let code): return "Gemini API error (HTTP \(code))"
        case .parsingError: return "Could not parse Gemini response"
        case .noResponse: return "No response from Gemini"
        }
    }
}
