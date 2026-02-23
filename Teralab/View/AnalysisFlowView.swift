import SwiftUI

struct AnalysisFlowView: View {
    @StateObject private var viewModel = AnalysisViewModel()
    @State private var step = 0 // 0: Selection, 1: Form, 2: Processing, 3: Result
    @State private var showingImagePicker = false
    #if canImport(UIKit)
    @State private var pickerSourceType: UIImagePickerController.SourceType = .camera
    @State private var pickedImage: UIImage? = nil
    #endif
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var nav: AppNavigation
    
    var body: some View {
        ZStack {
            Color.teraBackgroundDark.ignoresSafeArea()
            
            switch step {
            case 0:
                ImageSelectionView(
                    onCameraSelected: {
                        #if canImport(UIKit)
                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            pickerSourceType = .camera
                            showingImagePicker = true
                        } else {
                            // Camera not available (e.g. Simulator)
                            // Ideally show alert, but for now fallback to gallery or log
                            print("Camera not available")
                            // Optional: show alert
                        }
                        #endif
                    },
                    onGallerySelected: {
                        #if canImport(UIKit)
                        pickerSourceType = .photoLibrary
                        showingImagePicker = true
                        #endif
                    },
                    onBack: { dismiss() }
                )
            case 1:
                SampleFormView(
                    input: $viewModel.sampleInput,
                    onNext: {
                        step = 2
                        Task {
                            await viewModel.performAnalysis()
                            
                            // PERSIST TO DATABASE
                            if let result = viewModel.analysisResult {
                                let record = SampleRecord(
                                    date: viewModel.sampleInput.date,
                                    latitude: viewModel.sampleInput.latitude,
                                    longitude: viewModel.sampleInput.longitude,
                                    cropType: viewModel.sampleInput.cropType,
                                    depth: viewModel.sampleInput.depthCM,
                                    result: result
                                )
                                modelContext.insert(record)
                                try? modelContext.save()
                            }
                            
                            step = 3
                        }
                    },
                    onBack: { step = 0 }
                )
            case 2:
                ProcessingView()
            case 3:
                if let result = viewModel.analysisResult {
                    ResultView(result: result, onDismiss: {
                        withAnimation {
                            // Free users go to Home; premium users go to History
                            if PurchaseManager.shared.isSubscribed {
                                nav.selectedTab = 1 // History
                            } else {
                                nav.selectedTab = 0 // Home
                            }
                            step = 0
                        }
                    })
                } else {
                    Text("Analysis Error")
                        .font(.spaceGrotesk(size: 16))
                        .foregroundColor(.red)
                }
            default:
                EmptyView()
            }
        }
        .sheet(isPresented: $showingImagePicker) {
            #if canImport(UIKit)
            ImagePicker(selectedImage: $pickedImage, sourceType: pickerSourceType)
                .ignoresSafeArea()
            #else
            Text("Camera not available")
                .font(.spaceGrotesk(size: 16))
            #endif
        }
        .onChange(of: showingImagePicker) { oldValue, newValue in
            // When the sheet closes, process the image if there is one
            if !newValue {
                #if canImport(UIKit)
                processPickedImage()
                #endif
            }
        }
        .navigationBarHidden(true)
    }
    
    func processPickedImage() {
        #if canImport(UIKit)
        if let image = pickedImage {
            viewModel.sampleInput.imageData = image.jpegData(compressionQuality: 0.8)
            step = 1
            pickedImage = nil // Reset for next time
        }
        #endif
    }
}

// ... existing ProcessingView, ResultView, etc. ...

struct ProcessingView: View {
    var body: some View {
        VStack {
            ProgressView()
                .tint(.teraPrimary)
                .scaleEffect(2)
            Text("Analyzing sample and soil data...")
                .font(.spaceGrotesk(size: 16))
                .foregroundColor(.white)
                .padding(.top)
        }
    }
}

struct ResultView: View {
    let result: AnalysisResult
    var onDismiss: () -> Void
    var showExportButton: Bool = false
    var recordDate: Date = Date()
    var forcePremium: Bool = false
    
    @State private var showPaywall = false
    @State private var purchaseManager = PurchaseManager.shared
    @State private var pdfURL: URL?
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header result
                VStack(alignment: .leading, spacing: 8) {
                    Text("Final Diagnosis")
                        .font(.teraDisplayMedium)
                        .foregroundColor(.white)
                    
                    HStack {
                        Text("Analysis Confidence:")
                            .font(.spaceGrotesk(size: 12))
                            .foregroundColor(.gray)
                        Text("\(Int(result.confidenceScore * 100))%")
                            .font(.spaceGrotesk(size: 12, weight: .bold))
                            .foregroundColor(.teraPrimary)
                    }
                }
                .padding(.top, 20)
                
                // Physical Grid
                VStack(spacing: 1) {
                    ResultRow(label: "Estimated Texture", value: result.texture)
                    ResultRow(label: "Water Reserve (RAW)", value: String(format: "%.1f mm", result.rawMM))
                    ResultRow(label: "Water Balance (30d)", value: String(format: "%.1f mm", result.waterBalanceMM))
                    ResultRow(label: "Balance Status", value: result.balanceClassification)
                }
                .background(Color.white.opacity(0.05))
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
                
                // Risks (Basic)
                HStack(spacing: 16) {
                    RiskCard(title: "Compaction", risk: result.compactionRisk)
                    RiskCard(title: "Leaching", risk: result.leachingRisk)
                }

                // General Recommendations (Basic)
                VStack(alignment: .leading, spacing: 16) {
                    Label("Technical Diagnosis", systemImage: "bolt.shield")
                        .font(.spaceGrotesk(size: 14, weight: .bold))
                        .foregroundColor(.teraPrimary)
                    
                    ForEach(result.recommendationsGeneral) { rec in
                        RecommendationItem(rec: rec)
                    }
                }
                
                // MARK: - Premium Section (Indicators & Advanced Analysis)
                if purchaseManager.isSubscribed || forcePremium {
                    // AI-Powered Expert Indicators
                    if result.analysisSource == "gemini" {
                        VStack(alignment: .leading, spacing: 16) {
                            Label("Expert AI Panel", systemImage: "wand.and.stars")
                                .font(.spaceGrotesk(size: 14, weight: .bold))
                                .foregroundColor(.teraPrimary)
                            
                            VStack(spacing: 1) {
                                if let ph = result.estimatedPH {
                                    ResultRow(label: "Estimated pH", value: ph)
                                }
                                if let moisture = result.moistureState {
                                    ResultRow(label: "Moisture State", value: moisture)
                                }
                                if let om = result.organicMatterLevel {
                                    ResultRow(label: "Organic Matter", value: om)
                                }
                                if let color = result.colorDescription {
                                    ResultRow(label: "Soil Color", value: color)
                                }
                                if let structure = result.structureType {
                                    ResultRow(label: "Structure", value: structure)
                                }
                                if let infiltration = result.infiltrationRate {
                                    ResultRow(label: "Infiltration Rate", value: infiltration)
                                }
                            }
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.teraPrimary.opacity(0.3), lineWidth: 1)
                            )
                            
                            // Expert Risks
                            HStack(spacing: 16) {
                                if let salinity = result.salinityRisk {
                                    RiskCard(title: "Salinity", risk: salinity)
                                }
                                if let erosion = result.erosionRisk {
                                    RiskCard(title: "Erosion", risk: erosion.components(separatedBy: " - ").first ?? erosion)
                                }
                            }
                        }
                        .padding(.top, 8)
                    }
                }
                
                // Crop Specific Recommendations
                if let cropRecs = result.recommendationsCrop, !cropRecs.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        Label("Crop Maintenance", systemImage: "leaf")
                            .font(.spaceGrotesk(size: 14, weight: .bold))
                            .foregroundColor(.teraPrimary)
                        
                        ForEach(cropRecs) { rec in
                            RecommendationItem(rec: rec)
                        }
                    }
                    .padding(.top, 10)
                }
                
                // MARK: - Premium Section
                if !purchaseManager.isSubscribed && !forcePremium {
                    // Locked Placeholder
                    Button(action: { showPaywall = true }) {
                        ZStack {
                            // Blurred Content Simulation
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Label("Advanced Analysis", systemImage: "lock.fill")
                                        .font(.spaceGrotesk(size: 14, weight: .bold))
                                        .foregroundColor(.gray)
                                    Spacer()
                                }
                                
                                // Fake Data Rows (Blurred)
                                VStack(spacing: 12) {
                                    FakeResultRow(label: "Micronutrients (Zn, B, Mn)", value: "Optim....")
                                    FakeResultRow(label: "Cation Exchange Cap.", value: "15.4 c.....")
                                    FakeResultRow(label: "Fertilization Plan", value: "View P.....")
                                }
                            }
                            .blur(radius: 6)
                            .opacity(0.6)
                            
                            // Link Overlay
                            VStack(spacing: 8) {
                                Image(systemName: "lock.circle.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white)
                                    .shadow(color: .green.opacity(0.5), radius: 10)
                                
                                Text("Unlock full analysis")
                                    .font(.spaceGrotesk(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text("Access pH, salinity, erosion, expert AI diagnosis and personalized fertilization plans.")
                                    .font(.spaceGrotesk(size: 12))
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                            }
                            .padding()
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.02))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.05), lineWidth: 1)
                        )
                    }
                    .padding(.top, 10)
                } else {
                    // Premium Content
                    PremiumResultView(result: result)
                        .transition(.opacity)
                }
                
                if showExportButton, let url = pdfURL {
                    ShareLink(item: url) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Export Report PDF")
                        }
                        .font(.spaceGrotesk(size: 16, weight: .bold))
                        .foregroundColor(.teraPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.teraPrimary.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .padding(.top, 20)
                }
                
                Button(action: onDismiss) {
                    Text(showExportButton ? "CLOSE" : "FINISH")
                        .font(.spaceGrotesk(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.teraPrimary)
                        .cornerRadius(12)
                }
                .padding(.vertical, 20)
                
                // Extra spacer for the persistent TabBar
                Color.clear.frame(height: 120)
            }
            .padding()
        }
        .background(Color.teraBackgroundDark.ignoresSafeArea())
        .sheet(isPresented: $showPaywall) {
            PaywallView()
                .presentationDragIndicator(.visible)
        }
        .task {
            // Generate PDF on load if needed
            if showExportButton {
                 pdfURL = PDFManager.generatePDF(result: result, date: recordDate)
            }
        }
    }
}

struct FakeResultRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.spaceGrotesk(size: 14))
                .foregroundColor(.white.opacity(0.6))
            Spacer()
            Text(value)
                .font(.spaceGrotesk(size: 14, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.02))
    }
}

struct RiskCard: View {
    let title: String
    let risk: String
    
    var color: Color {
        switch risk.lowercased() {
        case "high": return .red
        case "medium": return .orange
        default: return .teraPrimary
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.spaceGrotesk(size: 10, weight: .bold))
                .foregroundColor(.gray)
            Text(risk)
                .font(.spaceGrotesk(size: 18, weight: .bold))
                .foregroundColor(color)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct RecommendationItem: View {
    let rec: Recommendation
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(rec.title)
                .font(.spaceGrotesk(size: 14, weight: .bold))
                .foregroundColor(.white)
            Text(rec.description)
                .font(.spaceGrotesk(size: 12))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.03))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

struct ResultRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.spaceGrotesk(size: 14))
                .foregroundColor(.white.opacity(0.6))
            Spacer()
            Text(value)
                .font(.spaceGrotesk(size: 14, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.02))
    }
}
