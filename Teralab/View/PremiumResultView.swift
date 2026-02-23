import SwiftUI

struct PremiumResultView: View {
    let result: AnalysisResult
    @State private var simulationRain: Double = 0
    @State private var simulationOM: Double = 0
    @State private var simulationDepth: Double = 0
    @State private var isSimulating = false
    
    // Simulate re-calculation
    var simulatedRAW: Double {
        let base = result.rawMM
        return base + (simulationOM * 3.0) + (simulationDepth * 1.5)
    }
    
    var simulatedBalance: Double {
        let base = result.waterBalanceMM
        return base + simulationRain
    }
    
    var body: some View {
        VStack(spacing: 24) {
            
            // 1. Soil Stability Index
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Label("Soil Stability Index", systemImage: "chart.bar.fill")
                        .font(.spaceGrotesk(size: 16, weight: .bold))
                        .foregroundColor(.teraPrimary)
                    Spacer()
                    Text("\(Int(result.soilHealthIndex))/100")
                        .font(.spaceGrotesk(size: 24, weight: .bold))
                        .foregroundColor(scoreColor(result.soilHealthIndex))
                }
                
                // Progress Bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 8)
                        
                        Capsule()
                            .fill(scoreColor(result.soilHealthIndex))
                            .frame(width: geo.size.width * (result.soilHealthIndex / 100), height: 8)
                    }
                }
                .frame(height: 8)
                
                // Sub-scores
                VStack(spacing: 8) {
                    ScoreRow(label: "Hydraulic Stability", score: result.breakdownSSI.hydraulicScore)
                    ScoreRow(label: "Nutrient Retention", score: result.breakdownSSI.retentionScore)
                    RiskRow(label: "Structural Risk", score: result.breakdownSSI.compactionScore) // Inverse logic visually
                }
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.teraPrimary.opacity(0.3), lineWidth: 1)
            )
            
            // 2. Forecast Risk Panel
            VStack(alignment: .leading, spacing: 16) {
                Label("Hydric Forecast (14d)", systemImage: "clock.arrow.circlepath")
                    .font(.spaceGrotesk(size: 14, weight: .bold))
                    .foregroundColor(.white)
                
                HStack(spacing: 12) {
                    ForecastItem(
                        label: "Deficit Prob.",
                        value: "\(Int(result.hydricForecast.deficitProbability * 100))%",
                        color: result.hydricForecast.deficitProbability > 0.5 ? .orange : .green
                    )
                    
                    ForecastItem(
                        label: "Saturation",
                        value: result.hydricForecast.saturationRisk,
                        color: result.hydricForecast.saturationRisk == "High" ? .red : .green
                    )
                    
                    ForecastItem(
                        label: "Exp. Balance",
                        value: String(format: "%.0f mm", result.hydricForecast.expectedBalance),
                        color: result.hydricForecast.expectedBalance < 0 ? .orange : .teraPrimary
                    )
                }
            }
            .padding()
            .background(Color.white.opacity(0.03))
            .cornerRadius(12)
            
            // 3. Scenario Simulator
            DisclosureGroup(
                content: {
                    VStack(spacing: 20) {
                        Divider().background(Color.white.opacity(0.1))
                        
                        SimulatorSlider(label: "Rainfall (+mm)", value: $simulationRain, range: 0...100)
                        SimulatorSlider(label: "Organic Matter (+%)", value: $simulationOM, range: 0...5)
                        SimulatorSlider(label: "Soil Depth (+cm)", value: $simulationDepth, range: 0...20)
                        
                        HStack {
                            VStack(alignment: .leading) {
                                Text("New RAW")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text(String(format: "%.1f mm", simulatedRAW))
                                    .font(.spaceGrotesk(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("New Balance")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text(String(format: "%.1f mm", simulatedBalance))
                                    .font(.spaceGrotesk(size: 16, weight: .bold))
                                    .foregroundColor(simulatedBalance < 0 ? .orange : .teraPrimary)
                            }
                        }
                        .padding(.top, 8)
                    }
                    .padding(.top, 10)
                },
                label: {
                    Label("Scenario Simulator", systemImage: "slider.horizontal.3")
                        .font(.spaceGrotesk(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
            )
            .padding()
            .background(Color.white.opacity(0.03))
            .cornerRadius(12)
            
            // 4. Extended Technical Diagnosis
            VStack(alignment: .leading, spacing: 16) {
                Label("Advanced Insights", systemImage: "book.closed.fill")
                    .font(.spaceGrotesk(size: 14, weight: .bold))
                    .foregroundColor(.teraPrimary)
                
                TechRow(label: "Hydric Behavior", text: result.extendedDiagnosis.hydricBehavior)
                TechRow(label: "Structural Stability", text: result.extendedDiagnosis.structuralStability)
                TechRow(label: "Monitor Priority", text: result.extendedDiagnosis.improvementPriority)
            }
            .padding()
            .background(Color.white.opacity(0.02))
            .cornerRadius(12)
        }
    }
    
    func scoreColor(_ score: Double) -> Color {
        if score < 40 { return .red }
        if score < 60 { return .orange }
        if score < 80 { return .yellow }
        return .teraPrimary
    }
}

struct ScoreRow: View {
    let label: String
    let score: Double
    
    var body: some View {
        HStack {
            Text(label)
                .font(.spaceGrotesk(size: 12))
                .foregroundColor(.gray)
            Spacer()
            Text("\(Int(score))")
                .font(.spaceGrotesk(size: 12, weight: .bold))
                .foregroundColor(.white)
        }
    }
}

struct RiskRow: View {
    let label: String
    let score: Double // Low (85) -> "Low Risk", High (30) -> "High Risk"
    
    var riskText: String {
        if score > 80 { return "Low" }
        if score > 50 { return "Medium" }
        return "High"
    }
    
    var color: Color {
        if score > 80 { return .green }
        if score > 50 { return .orange }
        return .red
    }
    
    var body: some View {
        HStack {
            Text(label)
                .font(.spaceGrotesk(size: 12))
                .foregroundColor(.gray)
            Spacer()
            Text(riskText)
                .font(.spaceGrotesk(size: 12, weight: .bold))
                .foregroundColor(color)
        }
    }
}

struct ForecastItem: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.gray)
                .lineLimit(1)
            Text(value)
                .font(.spaceGrotesk(size: 14, weight: .bold))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SimulatorSlider: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                Spacer()
                Text(String(format: "+%.0f", value))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.teraPrimary)
            }
            Slider(value: $value, in: range)
                .tint(.teraPrimary)
        }
    }
}

struct TechRow: View {
    let label: String
    let text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.gray)
            Text(text)
                .font(.spaceGrotesk(size: 13))
                .foregroundColor(.white.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
