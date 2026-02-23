import SwiftUI
import PDFKit

@MainActor
struct PDFManager {
    static func generatePDF(result: AnalysisResult, date: Date) -> URL {
        let renderer = ImageRenderer(content: AnalysisReportView(result: result, date: date))
        
        // A4 Size in points (595 x 842)
        renderer.scale = 1.0 // Adjust scale if needed, or rely on frame
        
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Teralab_Analysis_\(Date().timeIntervalSince1970).pdf")
        
        renderer.render { size, context in
            var box = CGRect(x: 0, y: 0, width: 595, height: 842)
            
            guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else {
                return
            }
            
            pdf.beginPDFPage(nil)
            context(pdf)
            pdf.endPDFPage()
            pdf.closePDF()
        }
        
        return url
    }
}

struct AnalysisReportView: View {
    let result: AnalysisResult
    let date: Date
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "tractor.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 40, height: 40)
                    .foregroundColor(Color(hex: "2f7f33")) // Primary Green
                
                Text("Teralab")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "2f7f33"))
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("ANALYSIS REPORT")
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundColor(.gray)
                        .tracking(2)
                    Text(date.formatted(date: .abbreviated, time: .shortened))
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                }
            }
            .padding(40)
            .background(Color(hex: "f6f8f6"))
            
            Divider()
            
            // Content
            VStack(alignment: .leading, spacing: 20) {
                // Soil Type
                HStack {
                    VStack(alignment: .leading) {
                        Text("DIAGNOSIS")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.gray)
                            .tracking(1)
                        Text(result.texture)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("CONFIDENCE")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.gray)
                            .tracking(1)
                        Text("\(Int(result.confidenceScore * 100))%")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color(hex: "2f7f33"))
                    }
                }
                .padding(.horizontal, 40)
                .padding(.top, 30)
                
                // Physical Grid
                VStack(spacing: 0) {
                    ReportRow(label: "Water Reserve (RAW)", value: String(format: "%.1f mm", result.rawMM))
                    Divider()
                    ReportRow(label: "Water Balance (30d)", value: String(format: "%.1f mm", result.waterBalanceMM))
                    Divider()
                    ReportRow(label: "Balance Status", value: result.balanceClassification)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal, 40)
                
                // Premium Data
                VStack(alignment: .leading, spacing: 10) {
                    Text("DETAILED BREAKDOWN")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.gray)
                        .tracking(1)
                    
                    VStack(spacing: 0) {
                        ReportRow(label: "Hydraulic Score", value: String(format: "%.1f", result.breakdownSSI.hydraulicScore))
                        Divider()
                        ReportRow(label: "Retention Score", value: String(format: "%.1f", result.breakdownSSI.retentionScore))
                        Divider()
                        ReportRow(label: "Saturation Risk", value: result.hydricForecast.saturationRisk)
                        Divider()
                        ReportRow(label: "Stuctural Stability", value: result.extendedDiagnosis.structuralStability)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
                }
                .padding(.horizontal, 40)
                
                // Recommendations
                VStack(alignment: .leading, spacing: 10) {
                    Text("RECOMMENDATIONS")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.gray)
                        .tracking(1)
                    
                    ForEach(result.recommendationsGeneral.prefix(3)) { rec in
                        HStack(alignment: .top, spacing: 10) {
                            Circle()
                                .fill(Color(hex: "2f7f33"))
                                .frame(width: 6, height: 6)
                                .padding(.top, 6)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(rec.title)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.black)
                                Text(rec.description)
                                    .font(.system(size: 11))
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.bottom, 8)
                    }
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                // Footer
                HStack {
                    Text("Generated by Teralab Precision Systems")
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                    Spacer()
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 10))
                        .foregroundColor(Color(hex: "2f7f33"))
                }
                .padding(40)
                .background(Color(hex: "f6f8f6"))
            }
        }
        .frame(width: 595, height: 842)
        .background(Color.white)
    }
}

struct ReportRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.black.opacity(0.7))
            Spacer()
            Text(value)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.black)
        }
        .padding(12)
    }
}
