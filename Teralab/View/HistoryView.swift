import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SampleRecord.date, order: .reverse) private var samples: [SampleRecord]
    @EnvironmentObject var nav: AppNavigation
    
    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    @State private var searchText = ""
    @State private var selectedSample: SampleRecord?
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Header
            HStack(alignment: .center, spacing: 16) {
                Button(action: {
                    withAnimation { nav.selectedTab = 0 }
                }) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.teraPrimary)
                        .frame(width: 44, height: 44)
                        .background(Color.teraPrimary.opacity(0.1))
                        .clipShape(Circle())
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Analysis History")
                        .font(.spaceGrotesk(size: 22, weight: .bold))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.teraPrimary)
                            .frame(width: 8, height: 8)
                        Text("PRO ACCOUNT")
                            .font(.spaceGrotesk(size: 10, weight: .bold))
                            .foregroundColor(.teraPrimary)
                            .tracking(2)
                    }
                }
                
                Spacer()
                
                Button(action: {}) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 20)
            .background(Color.teraBackgroundDark.opacity(0.8))
            .background(.ultraThinMaterial)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    // MARK: - Calendar Section
                    CalendarCard(
                        selectedDate: $selectedDate,
                        currentMonth: $currentMonth,
                        samples: samples
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    
                    // MARK: - Samples List
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Text("Samples for \(selectedDate.formatted(date: .abbreviated, time: .omitted))")
                                .font(.spaceGrotesk(size: 11, weight: .bold))
                                .foregroundColor(.gray)
                                .tracking(2)
                            
                            Spacer()
                            
                            let count = filteredSamples().count
                            Text("\(count) \(count == 1 ? "Entry" : "Entries") Found")
                                .font(.spaceGrotesk(size: 10, weight: .medium))
                                .foregroundColor(.teraPrimary)
                        }
                        .padding(.horizontal, 4)
                        
                        if filteredSamples().isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "tray")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white.opacity(0.1))
                                Text("No samples found for this date")
                                    .font(.spaceGrotesk(size: 14))
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(filteredSamples()) { sample in
                                    SampleHistoryCard(sample: sample)
                                        .onTapGesture {
                                            selectedSample = sample
                                        }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Color.clear.frame(height: 120) // Bottom TabBar spacing
                }
            }
        }
        .background(Color.teraBackgroundDark.ignoresSafeArea())
        .sheet(item: $selectedSample) { sample in
            if let result = sample.result {
                ResultView(
                    result: result,
                    onDismiss: { selectedSample = nil },
                    showExportButton: true,
                    recordDate: sample.date,
                    forcePremium: true
                )
                .presentationDragIndicator(.visible)
            } else {
                Text("Error loading data")
                    .foregroundColor(.white)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            Button(action: {
                withAnimation { nav.selectedTab = 2 }
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.teraPrimary)
                    .clipShape(Circle())
                    .shadow(color: Color.teraPrimary.opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .padding(.trailing, 24)
            .padding(.bottom, 110)
        }
    }
    
    private func filteredSamples() -> [SampleRecord] {
        samples.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }
}

struct CalendarCard: View {
    @Binding var selectedDate: Date
    @Binding var currentMonth: Date
    let samples: [SampleRecord]
    
    let daysOfWeek = ["M", "T", "W", "T", "F", "S", "S"]
    
    var body: some View {
        VStack(spacing: 20) {
            // Month Picker Header
            HStack {
                Text(currentMonth.formatted(.dateTime.month(.wide).year()))
                    .font(.spaceGrotesk(size: 16, weight: .bold))
                    .foregroundColor(.teraPrimary)
                    .textCase(.uppercase)
                    .tracking(2)
                
                Spacer()
                
                HStack(spacing: 20) {
                    Button(action: { changeMonth(by: -1) }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.gray)
                    }
                    
                    Button(action: { changeMonth(by: 1) }) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal, 4)
            
            // Days Header
            HStack(spacing: 0) {
                ForEach(Array(daysOfWeek.enumerated()), id: \.offset) { index, day in
                    Text(day)
                        .font(.spaceGrotesk(size: 10, weight: .bold))
                        .foregroundColor(.gray.opacity(0.6))
                        .frame(maxWidth: .infinity)
                }
            }
            
            // Grid
            let days = generateDays()
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(Array(days.enumerated()), id: \.offset) { index, date in
                    if let date = date {
                        CalendarDayView(
                            date: date,
                            isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                            hasSample: samples.contains { Calendar.current.isDate($0.date, inSameDayAs: date) },
                            isCurrentMonth: Calendar.current.isDate(date, equalTo: currentMonth, toGranularity: .month)
                        )
                        .onTapGesture {
                            selectedDate = date
                            currentMonth = date
                        }
                    } else {
                        Color.clear.aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.03))
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
    
    private func changeMonth(by value: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: value, to: currentMonth) {
            currentMonth = newMonth
        }
    }
    
    private func generateDays() -> [Date?] {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let firstOfMonth = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: firstOfMonth) else { return [] }
        
        let firstWeekday = calendar.component(.weekday, from: firstOfMonth)
        // Adjust for Monday start (Swift weekday is 1=Sun)
        let offset = (firstWeekday + 5) % 7 
        
        var days: [Date?] = Array(repeating: nil, count: offset)
        
        for day in 1...range.count {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstOfMonth) {
                days.append(date)
            }
        }
        
        return days
    }
}

struct CalendarDayView: View {
    let date: Date
    let isSelected: Bool
    let hasSample: Bool
    let isCurrentMonth: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.spaceGrotesk(size: 14, weight: isSelected ? .bold : .medium))
                .foregroundColor(isSelected ? .white : (isCurrentMonth ? .white.opacity(0.9) : .white.opacity(0.2)))
            
            if hasSample {
                Circle()
                    .fill(isSelected ? .white : Color.teraPrimary)
                    .frame(width: 4, height: 4)
            } else {
                Circle().fill(.clear).frame(width: 4, height: 4)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .background(
            Circle()
                .fill(isSelected ? Color.teraPrimary : Color.clear)
        )
    }
}

struct SampleHistoryCard: View {
    let sample: SampleRecord
    
    var body: some View {
        HStack(spacing: 16) {
            // Placeholder Image
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 60, height: 60)
                
                Image(systemName: "camera.fill")
                    .foregroundColor(.teraPrimary.opacity(0.3))
            }
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Sample \(String(format: "%03d", Int.random(in: 1...999))): \(sample.result?.texture ?? "Unknown")")
                        .font(.spaceGrotesk(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                }
                
                Text("\(sample.date.formatted(date: .omitted, time: .shortened)) • \(sample.cropType ?? "No Crop") @ \(Int(sample.depth))cm")
                    .font(.spaceGrotesk(size: 11))
                    .foregroundColor(.gray)
                
                HStack(spacing: 12) {
                    Text("HEALTHY")
                        .font(.spaceGrotesk(size: 10, weight: .bold))
                        .foregroundColor(.teraPrimary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.teraPrimary.opacity(0.1))
                        .cornerRadius(4)
                    
                    Text("PH: 6.8")
                        .font(.spaceGrotesk(size: 10, weight: .medium))
                        .italic()
                        .foregroundColor(.gray)
                }
                .padding(.top, 4)
            }
            
            Circle()
                .fill(Color(hex: "10b981"))
                .frame(width: 8, height: 8)
                .shadow(color: Color(hex: "10b981").opacity(0.6), radius: 4)
        }
        .padding(12)
        .background(Color.white.opacity(0.03))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}
