import SwiftUI

struct ImageSelectionView: View {
    var onCameraSelected: () -> Void
    var onGallerySelected: () -> Void
    var onBack: () -> Void
    
    @State private var showInfoModal = false
    
    var body: some View {
        ZStack {
            // Background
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
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        Text("Teralab Analysis")
                            .font(.spaceGrotesk(size: 16, weight: .bold))
                            .foregroundColor(.white)
                        Text("LAB-GRADE PRECISION")
                            .font(.spaceGrotesk(size: 10, weight: .bold))
                            .tracking(2)
                            .foregroundColor(.teraPrimary)
                    }
                    
                    Spacer()
                    
                    Button(action: { showInfoModal = true }) {
                        Circle()
                            .fill(Color.teraPrimary.opacity(0.1))
                            .frame(width: 40, height: 40)
                            .overlay(
                                Image(systemName: "info.circle")
                                    .foregroundColor(.teraPrimary)
                            )
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 20)
                .background(Color.teraBackgroundDark.opacity(0.5))
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(Color.teraPrimary.opacity(0.1)),
                    alignment: .bottom
                )
                
                Color.clear.frame(height: 40)
                
                // MARK: - Main Content
                VStack(spacing: 40) {
                    // Title and Description
                    VStack(spacing: 12) {
                        Text("Start Analysis")
                            .font(.spaceGrotesk(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Select the image source to start the laboratory processing.")
                            .font(.spaceGrotesk(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                            .lineSpacing(4)
                    }
                    .padding(.top, 20)
                    
                    // Action Buttons
                    VStack(spacing: 24) {
                        // Button 1: Take Photo
                        Button(action: onCameraSelected) {
                            VStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white.opacity(0.1))
                                        .frame(width: 80, height: 80)
                                    
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(.white)
                                }
                                
                                VStack(spacing: 4) {
                                    Text("Take Photo")
                                        .font(.spaceGrotesk(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                    
                                    Text("Real-time camera")
                                        .font(.spaceGrotesk(size: 14))
                                        .foregroundColor(.white.opacity(0.8))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                            .background(Color.teraPrimary)
                            .cornerRadius(24)
                            .shadow(color: Color.teraPrimary.opacity(0.6), radius: 20, x: 0, y: 10)
                            .overlay(
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white.opacity(0.3))
                                    .padding(.trailing, 24),
                                alignment: .trailing
                            )
                        }
                        
                        // Button 2: Gallery
                        Button(action: onGallerySelected) {
                            VStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(Color.teraPrimary.opacity(0.1))
                                        .frame(width: 80, height: 80)
                                    
                                    Image(systemName: "photo.on.rectangle.angled")
                                        .font(.system(size: 40))
                                        .foregroundColor(.teraPrimary)
                                }
                                
                                VStack(spacing: 4) {
                                    Text("Gallery")
                                        .font(.spaceGrotesk(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                    
                                    Text("Upload existing file")
                                        .font(.spaceGrotesk(size: 14))
                                        .foregroundColor(.white.opacity(0.4))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(24)
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                            .overlay(
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white.opacity(0.1))
                                    .padding(.trailing, 24),
                                alignment: .trailing
                            )
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
        .sheet(isPresented: $showInfoModal) {
            SamplingGuidanceView()
                .presentationDetents([.medium])
                .presentationBackground(.ultraThinMaterial)
                .presentationDragIndicator(.visible)
        }
        .navigationBarHidden(true)
    }
}


