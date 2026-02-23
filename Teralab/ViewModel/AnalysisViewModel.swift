import SwiftUI
import Combine

@MainActor
class AnalysisViewModel: ObservableObject {
    @Published var sampleInput = SampleInput(latitude: 0, longitude: 0, depthCM: 20, cropType: nil, date: Date())
    @Published var isAnalyzing = false
    @Published var analysisResult: AnalysisResult?
    @Published var errorMessage: String?
    @Published var dataSourceInfo: String = ""
    
    private let climateService: ClimateService
    private let soilService: SoilService
    private let elevationService: ElevationService
    
    init(climateService: ClimateService = ResilientClimateService(),
         soilService: SoilService = ResilientSoilService(),
         elevationService: ElevationService = ResilientElevationService()) {
        self.climateService = climateService
        self.soilService = soilService
        self.elevationService = elevationService
    }
    
    @MainActor
    func performAnalysis() async {
        self.isAnalyzing = true
        self.errorMessage = nil
        self.dataSourceInfo = ""
        
        do {
            // 1. Fetch all environmental data in parallel
            async let climate = climateService.fetchClimateData(lat: sampleInput.latitude, lon: sampleInput.longitude)
            async let soil = soilService.fetchSoilData(lat: sampleInput.latitude, lon: sampleInput.longitude)
            async let slope = elevationService.fetchSlope(lat: sampleInput.latitude, lon: sampleInput.longitude)
            
            let (cData, sData, slopeData) = try await (climate, soil, slope)
            
            // 2. Run Gemini AI Analysis (with math fallback built-in)
            let result = await AnalysisEngine.runWithGemini(
                sample: sampleInput,
                climateData: cData,
                soilData: sData,
                slope: slopeData
            )
            
            // 3. Success
            self.analysisResult = result
            
            let source = result.analysisSource == "gemini" ? "🤖 AI" : "📐 Math"
            self.dataSourceInfo = String(format: "%@ | 📍 %.2f, %.2f | Clay: %.0f%% Sand: %.0f%%",
                                          source,
                                          sampleInput.latitude, sampleInput.longitude,
                                          sData.clay, sData.sand)
            
        } catch {
            self.errorMessage = "Error: \(error.localizedDescription)"
        }
        
        self.isAnalyzing = false
    }
}
