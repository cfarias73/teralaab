import Foundation
import SwiftData

// MARK: - Input Models

struct SampleInput: Codable {
    var id: UUID = UUID()
    var imageData: Data?
    var latitude: Double
    var longitude: Double
    var depthCM: Double
    var cropType: String?
    var date: Date
}

struct EnvironmentalData: Codable {
    var precipitation30d: Double
    var precipitation7d: Double // Required for compaction
    var evapotranspiration30d: Double
    var clayPercentage: Double
    var sandPercentage: Double
    var siltPercentage: Double
    var slope: Double
    var avgTemp: Double
    var organicMatterPercentage: Double? // Optional
    var bulkDensity: Double? // Optional
}

struct ImageAdjustment: Codable {
    var dominantColor: String
    var estimatedTexture: VisualTexture
    var organicMatterPresent: Bool
    
    enum VisualTexture: String, Codable {
        case fine
        case coarse
        case medium
    }
}

// MARK: - Output Models

struct AnalysisResult: Codable {
    var texture: String
    var rawMM: Double
    var waterBalanceMM: Double
    var balanceClassification: String
    var compactionRisk: String
    var leachingRisk: String
    var recommendationsGeneral: [Recommendation]
    var recommendationsCrop: [Recommendation]?
    var confidenceScore: Double
    
    // Premium fields
    var soilHealthIndex: Double
    var breakdownSSI: SoilHealthBreakdown
    var hydricForecast: HydricForecast
    var extendedDiagnosis: ExtendedDiagnosis
    
    // New AI-powered indicators (optional for backward compatibility with saved records)
    var estimatedPH: String?
    var moistureState: String?
    var organicMatterLevel: String?
    var salinityRisk: String?
    var erosionRisk: String?
    var infiltrationRate: String?
    var biologicalActivity: String?
    var colorDescription: String?
    var structureType: String?
    var analysisSource: String? // "gemini" or "mathematical"
}

struct Recommendation: Codable, Identifiable {
    var id: UUID = UUID()
    var title: String
    var description: String
    var type: RecommendationType
}

enum RecommendationType: String, Codable {
    case irrigation
    case fertilization
    case soilManagement
    case warning
    case general
}

// MARK: - Premium Models

struct SoilHealthBreakdown: Codable {
    var totalScore: Double
    var hydraulicScore: Double
    var retentionScore: Double
    var compactionScore: Double
    var leachingScore: Double
    var textureScore: Double
}

struct HydricForecast: Codable {
    var deficitProbability: Double
    var saturationRisk: String // Low, Medium, High
    var expectedBalance: Double
}

struct ExtendedDiagnosis: Codable {
    var hydricBehavior: String
    var structuralStability: String
    var nutrientMobility: String
    var improvementPriority: String
}

// MARK: - Persistence Models (SwiftData)

@Model
final class SampleRecord {
    var id: UUID
    var date: Date
    var latitude: Double
    var longitude: Double
    var cropType: String?
    var depth: Double
    var serializedResult: Data
    var confidenceScore: Double
    
    init(id: UUID = UUID(), date: Date, latitude: Double, longitude: Double, cropType: String?, depth: Double, result: AnalysisResult) {
        self.id = id
        self.date = date
        self.latitude = latitude
        self.longitude = longitude
        self.cropType = cropType
        self.depth = depth
        self.confidenceScore = result.confidenceScore
        
        do {
            self.serializedResult = try JSONEncoder().encode(result)
        } catch {
            self.serializedResult = Data()
        }
    }
    
    var result: AnalysisResult? {
        try? JSONDecoder().decode(AnalysisResult.self, from: serializedResult)
    }
}
