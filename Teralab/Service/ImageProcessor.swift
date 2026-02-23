import Foundation
#if canImport(UIKit)
import UIKit

struct ImageProcessor {
    
    /// Analyzes the REAL image to detect darkness (Organic Matter) and texture (Fine vs Coarse)
    static func analyze(imageData: Data) async -> ImageAdjustment {
        guard let image = UIImage(data: imageData) else {
            return ImageAdjustment(dominantColor: "Unknown", estimatedTexture: .medium, organicMatterPresent: false)
        }
        
        // Extract average brightness to estimate organic matter richness
        let brightness = image.averageBrightness()
        let isDark = brightness < 0.60 // Dark soils tend to have more OM
        
        // Estimate texture by analyzing pixel variance (rough vs smooth surface)
        let textureResult = image.analyzeTexture()
        
        let dominantColor: String
        if brightness < 0.35 {
            dominantColor = "Dark Brown (Very Rich)"
        } else if brightness < 0.50 {
            dominantColor = "Dark Brown (Rich)"
        } else if brightness < 0.65 {
            dominantColor = "Medium Brown"
        } else {
            dominantColor = "Light Brown (Sandy)"
        }
        
        return ImageAdjustment(
            dominantColor: dominantColor,
            estimatedTexture: textureResult,
            organicMatterPresent: isDark
        )
    }
}

// MARK: - Helper Extensions for Real Image Processing
extension UIImage {
    func averageBrightness() -> Double {
        guard let cgImage = self.cgImage,
              let dataProvider = cgImage.dataProvider,
              let data = dataProvider.data else { return 0.5 }
        
        let length = CFDataGetLength(data)
        guard length > 0 else { return 0.5 }
        
        var buffer = [UInt8](repeating: 0, count: length)
        CFDataGetBytes(data, CFRange(location: 0, length: length), &buffer)
        
        var totalBrightness: Double = 0
        let bytesPerPixel = cgImage.bitsPerPixel / 8
        let step = max(1, bytesPerPixel * 20) // Sample every 20 pixels
        var count = 0
        
        var i = 0
        while i + 2 < length {
            let r = Double(buffer[i]) / 255.0
            let g = Double(buffer[i + 1]) / 255.0
            let b = Double(buffer[i + 2]) / 255.0
            // Luminance formula (perceptual weighting)
            totalBrightness += (0.299 * r + 0.587 * g + 0.114 * b)
            count += 1
            i += step
        }
        
        return count > 0 ? totalBrightness / Double(count) : 0.5
    }
    
    /// Analyzes the variance of pixel intensities to determine texture.
    /// High variance = coarse/granular texture (sandy)
    /// Low variance = smooth/fine texture (clayey)
    func analyzeTexture() -> ImageAdjustment.VisualTexture {
        guard let cgImage = self.cgImage,
              let dataProvider = cgImage.dataProvider,
              let data = dataProvider.data else { return .medium }
        
        let length = CFDataGetLength(data)
        guard length > 0 else { return .medium }
        
        var buffer = [UInt8](repeating: 0, count: length)
        CFDataGetBytes(data, CFRange(location: 0, length: length), &buffer)
        
        let bytesPerPixel = cgImage.bitsPerPixel / 8
        let step = max(1, bytesPerPixel * 15)
        
        // Collect brightness samples
        var samples: [Double] = []
        var i = 0
        while i + 2 < length {
            let r = Double(buffer[i]) / 255.0
            let g = Double(buffer[i + 1]) / 255.0
            let b = Double(buffer[i + 2]) / 255.0
            samples.append((r + g + b) / 3.0)
            i += step
        }
        
        guard samples.count > 10 else { return .medium }
        
        // Calculate variance of brightness
        let mean = samples.reduce(0, +) / Double(samples.count)
        let variance = samples.reduce(0) { $0 + pow($1 - mean, 2) } / Double(samples.count)
        
        // High variance → coarse texture (sandy, granular)
        // Low variance → fine texture (clayey, smooth)
        if variance > 0.025 {
            return .coarse
        } else if variance < 0.008 {
            return .fine
        } else {
            return .medium
        }
    }
}
#else
struct ImageProcessor {
    static func analyze(imageData: Data) async -> ImageAdjustment {
        return ImageAdjustment(dominantColor: "Brown", estimatedTexture: .medium, organicMatterPresent: false)
    }
}
#endif
