import SwiftUI
import CoreLocation

struct SampleFormView: View {
    @Binding var input: SampleInput
    var onNext: () -> Void
    var onBack: () -> Void
    
    @StateObject private var locationManager = LocationManager()
    @State private var locationCoordsText: String = "Lat: -33.4542 / Lon: -70.6661" // Default placeholder
    @State private var showInfoModal = false
    
    // Crop options
    let cropOptions = [
        "Maize (Corn)",
        "Wheat",
        "Rice",
        "Soybean",
        "Potato",
        "Tomato",
        "Grapevine",
        "Sugarcane",
        "Cotton",
        "Coffee",
        "Other / Multi-crop"
    ]
    
    var body: some View {
        ZStack {
            Color.teraBackgroundDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // MARK: - Header
                HStack {
                    Button(action: onBack) {
                        Circle()
                            .fill(Color.teraPrimary.opacity(0.1))
                            .frame(width: 40, height: 40)
                            .overlay(
                                Image(systemName: "arrow.left")
                                    .foregroundColor(.teraPrimary)
                            )
                    }
                    
                    Text("NEW SAMPLING")
                        .font(.spaceGrotesk(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.leading, 12)
                    
                    Spacer()
                    
                    Button(action: { 
                        showInfoModal = true 
                    }) {
                        Circle()
                            .fill(Color.teraPrimary.opacity(0.1))
                            .frame(width: 40, height: 40)
                            .overlay(
                                Image(systemName: "info.circle")
                                    .foregroundColor(.teraPrimary)
                            )
                    }
                    .contentShape(Circle()) // Improve hit detection
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 20)
                .background(Color.teraBackgroundDark.opacity(0.95))
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        
                        // MARK: - Selected Image
                        if let imageData = input.imageData, let uiImage = UIImage(data: imageData) {
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 180)
                                    .frame(maxWidth: .infinity)
                                    .cornerRadius(12)
                                    .clipped()
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.teraPrimary.opacity(0.3), lineWidth: 1)
                                    )
                                
                                Button(action: onBack) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "trash.fill")
                                            .font(.system(size: 14))
                                        Text("Retake")
                                            .font(.spaceGrotesk(size: 12, weight: .bold))
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.black.opacity(0.7))
                                    .foregroundColor(.white)
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                    )
                                }
                                .padding(12)
                            }
                            .padding(.bottom, 12)
                        }

                        // MARK: - Ubicación
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(icon: "location.fill", title: "LOCATION")
                            
                            VStack(spacing: 16) {
                                Button(action: {
                                    locationManager.requestPermission()
                                    locationManager.requestLocation()
                                }) {
                                    HStack {
                                        Image(systemName: "location.viewfinder")
                                        Text("Get Location")
                                            .font(.spaceGrotesk(size: 14, weight: .bold))
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(Color.teraPrimary)
                                    .cornerRadius(8)
                                    .shadow(color: Color.teraPrimary.opacity(0.2), radius: 8, x: 0, y: 4)
                                }
                                
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("CURRENT COORDINATES")
                                            .font(.spaceGrotesk(size: 10, weight: .bold))
                                            .foregroundColor(.teraPrimary.opacity(0.6))
                                        Text(locationCoordsText)
                                            .font(.spaceGrotesk(size: 11, weight: .medium))
                                            .foregroundColor(.gray)
                                    }
                                    Spacer()
                                    if locationManager.location != nil {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.teraPrimary)
                                    } else {
                                        ProgressView()
                                            .scaleEffect(0.7)
                                    }
                                }
                            }
                            .padding()
                            .background(Color.teraSurfaceDark.opacity(0.4))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.teraPrimary.opacity(0.2), lineWidth: 1)
                            )
                        }
                        .onChange(of: locationManager.location) { oldValue, newLocation in
                            if let loc = newLocation {
                                input.latitude = loc.coordinate.latitude
                                input.longitude = loc.coordinate.longitude
                                locationCoordsText = String(format: "Lat: %.4f / Lon: %.4f", loc.coordinate.latitude, loc.coordinate.longitude)
                            }
                        }
                        
                        // MARK: - Fecha
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(icon: "calendar", title: "DATE")
                            
                            HStack {
                                Image(systemName: "calendar")
                                    .foregroundColor(.teraPrimary.opacity(0.6))
                                DatePicker("", selection: $input.date, displayedComponents: .date)
                                    .labelsHidden()
                                    .colorScheme(.dark) // Force dark mode picker
                                Spacer()
                            }
                            .padding()
                            .background(Color.teraSurfaceDark)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.teraPrimary.opacity(0.3), lineWidth: 1)
                            )
                        }
                        
                        // MARK: - Profundidad
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(icon: "ruler.fill", title: "DEPTH (CM)")
                            
                            ZStack(alignment: .trailing) {
                                TextField("Eg: 30", value: $input.depthCM, format: .number)
                                    .keyboardType(.numberPad)
                                    .font(.spaceGrotesk(size: 18, weight: .bold))
                                    .padding()
                                    .background(Color.teraSurfaceDark)
                                    .cornerRadius(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.teraPrimary.opacity(0.5), lineWidth: 2)
                                    )
                                    .foregroundColor(.white)
                                
                                Text("CM")
                                    .font(.spaceGrotesk(size: 14, weight: .bold))
                                    .foregroundColor(.teraPrimary)
                                    .padding(.trailing, 16)
                            }
                            
                            Text("Recommended sampling depth is between 20cm and 40cm.")
                                .font(.spaceGrotesk(size: 12))
                                .foregroundColor(.gray)
                                .italic()
                        }
                        
                        // MARK: - Cultivo
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(icon: "leaf.fill", title: "CROP")
                            
                            Menu {
                                ForEach(cropOptions, id: \.self) { option in
                                    Button(option) {
                                        input.cropType = option
                                    }
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "leaf") // Assuming 'spa' equivalent
                                        .foregroundColor(.teraPrimary.opacity(0.6))
                                    
                                    Text(input.cropType ?? "Select crop type")
                                        .font(.spaceGrotesk(size: 16))
                                        .foregroundColor(input.cropType == nil ? .gray : .white)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.up.chevron.down")
                                        .foregroundColor(.teraPrimary.opacity(0.6))
                                }
                                .padding()
                                .background(Color.teraSurfaceDark)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.teraPrimary.opacity(0.3), lineWidth: 1)
                                )
                            }
                        }
                        
                        // MARK: - Info Card
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "chart.bar.doc.horizontal.fill")
                                .foregroundColor(.teraPrimary)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("TECHNICAL SAMPLE")
                                    .font(.spaceGrotesk(size: 10, weight: .bold))
                                    .foregroundColor(.teraPrimary)
                                Text("Collected data will be sent to Teralab network for automated physicochemical analysis.")
                                    .font(.spaceGrotesk(size: 12))
                                    .foregroundColor(.gray)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding()
                        .background(Color.teraPrimary.opacity(0.05))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.teraPrimary.opacity(0.1), lineWidth: 1)
                        )
                        // MARK: - Action Button
                        VStack(spacing: 8) {
                            Button(action: onNext) {
                                HStack {
                                    Text("ANALYZE SOIL")
                                        .font(.spaceGrotesk(size: 16, weight: .bold))
                                        .tracking(2)
                                    Image(systemName: "flask.fill")
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.teraPrimary)
                                .cornerRadius(12)
                                .shadow(color: Color.teraPrimary.opacity(0.3), radius: 10, x: 0, y: 5)
                            }
                            
                            Text("TERALAB PRECISION SYSTEMS V4.2")
                                .font(.spaceGrotesk(size: 10, weight: .medium))
                                .foregroundColor(.gray)
                                .tracking(1)
                        }
                        .padding(.top, 20)
                        
                        // Extra spacer for the persistent TabBar
                        Color.clear.frame(height: 100)
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $showInfoModal) {
            SamplingGuidanceView()
                .presentationDetents([.medium])
                .presentationBackground(.ultraThinMaterial)
                .presentationDragIndicator(.visible)
        }
    }
}

struct SamplingGuidanceView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Base background for contrast
            Color.teraBackgroundDark.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Text("Sampling Guide")
                        .font(.spaceGrotesk(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.5))
                            .font(.title3)
                    }
                }
                
                VStack(alignment: .leading, spacing: 20) {
                    GuidanceRow(
                        icon: "externaldrive.fill.badge.plus",
                        title: "Soil Collection",
                        desc: "Clear surface debris and extract soil from a depth of 20-40cm using a clean tool."
                    )
                    
                    GuidanceRow(
                        icon: "camera.shutter.button.fill",
                        title: "Photography",
                        desc: "Use natural daylight. Ensure the sample is in focus and avoid direct shadows."
                    )
                    
                    GuidanceRow(
                        icon: "checkmark.seal.fill",
                        title: "Precision",
                        desc: "Clean samples produce high-confidence physicochemical results."
                    )
                }
                
                Spacer()
            }
            .padding(30)
        }
    }
}

struct GuidanceRow: View {
    let icon: String
    let title: String
    let desc: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .foregroundColor(.teraPrimary)
                .font(.system(size: 20))
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.spaceGrotesk(size: 14, weight: .bold))
                    .foregroundColor(.white)
                Text(desc)
                    .font(.spaceGrotesk(size: 13))
                    .foregroundColor(.white.opacity(0.6))
                    .lineSpacing(2)
            }
        }
    }
}

struct SectionHeader: View {
    let icon: String
    let title: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.teraPrimary)
                .font(.system(size: 18))
            Text(title)
                .font(.spaceGrotesk(size: 12, weight: .bold))
                .foregroundColor(.teraPrimary)
                .tracking(1)
        }
    }
}
