import Foundation
import CoreLocation

// MARK: - Protocols

protocol ClimateService {
    func fetchClimateData(lat: Double, lon: Double) async throws -> (precip30: Double, precip7: Double, precip3d: Double, evap: Double, tempMax: Double, tempMin: Double)
}

protocol SoilService {
    func fetchSoilData(lat: Double, lon: Double) async throws -> (clay: Double, sand: Double, silt: Double, om: Double?, bd: Double?)
}

protocol ElevationService {
    func fetchSlope(lat: Double, lon: Double) async throws -> Double
}

// MARK: - Error Types

enum ServiceError: Error, LocalizedError {
    case invalidURL
    case parsingError
    case networkError

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid API URL"
        case .parsingError: return "Could not parse API response"
        case .networkError: return "Network connection error"
        }
    }
}

// MARK: - Real Climate Service (Open-Meteo API - Free, No Key Required)

class RealClimateService: ClimateService {
    func fetchClimateData(lat: Double, lon: Double) async throws -> (precip30: Double, precip7: Double, precip3d: Double, evap: Double, tempMax: Double, tempMin: Double) {
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&daily=precipitation_sum,et0_fao_evapotranspiration,temperature_2m_max,temperature_2m_min&past_days=30&forecast_days=0&timezone=auto"

        guard let url = URL(string: urlString) else { throw ServiceError.invalidURL }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw ServiceError.networkError
        }

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let daily = json["daily"] as? [String: Any],
              let precipArray = daily["precipitation_sum"] as? [Double?],
              let evapArray = daily["et0_fao_evapotranspiration"] as? [Double?] else {
            throw ServiceError.parsingError
        }

        // Sum all days for 30-day totals
        let allPrecip = precipArray.compactMap { $0 }
        let precip30 = allPrecip.reduce(0, +)

        // Sum last 7 days only
        let last7 = Array(allPrecip.suffix(7))
        let precip7 = last7.reduce(0, +)

        // Sum last 3 days
        let last3 = Array(allPrecip.suffix(3))
        let precip3d = last3.reduce(0, +)

        // Sum all evapotranspiration for 30-day total
        let evap30 = evapArray.compactMap { $0 }.reduce(0, +)

        // Temperature extremes
        let tempMaxArray = (daily["temperature_2m_max"] as? [Double?])?.compactMap { $0 } ?? []
        let tempMinArray = (daily["temperature_2m_min"] as? [Double?])?.compactMap { $0 } ?? []
        let tempMax = tempMaxArray.max() ?? 25.0
        let tempMin = tempMinArray.min() ?? 10.0

        return (precip30: precip30, precip7: precip7, precip3d: precip3d, evap: evap30, tempMax: tempMax, tempMin: tempMin)
    }
}

// MARK: - Real Soil Service (SoilGrids API by ISRIC - Free, No Key Required)

class RealSoilService: SoilService {
    func fetchSoilData(lat: Double, lon: Double) async throws -> (clay: Double, sand: Double, silt: Double, om: Double?, bd: Double?) {
        let urlString = "https://rest.isric.org/soilgrids/v2.0/properties/query?lon=\(lon)&lat=\(lat)&property=clay&property=sand&property=silt&property=ocd&property=bdod&depth=0-30cm&value=mean"

        guard let url = URL(string: urlString) else { throw ServiceError.invalidURL }

        var request = URLRequest(url: url)
        request.timeoutInterval = 15

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw ServiceError.networkError
        }

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let properties = json["properties"] as? [String: Any],
              let layers = properties["layers"] as? [[String: Any]] else {
            throw ServiceError.parsingError
        }

        var clay: Double = 20.0
        var sand: Double = 40.0
        var silt: Double = 40.0
        var om: Double? = nil
        var bd: Double? = nil

        for layer in layers {
            guard let name = layer["name"] as? String,
                  let depths = layer["depths"] as? [[String: Any]],
                  let firstDepth = depths.first,
                  let values = firstDepth["values"] as? [String: Any],
                  let mean = values["mean"] as? Double else { continue }

            switch name {
            case "clay":
                clay = mean / 10.0   // SoilGrids returns g/kg → convert to %
            case "sand":
                sand = mean / 10.0
            case "silt":
                silt = mean / 10.0
            case "ocd":
                om = mean / 10.0     // g/kg → %
            case "bdod":
                bd = mean / 100.0    // cg/cm³ → g/cm³
            default:
                break
            }
        }

        return (clay: clay, sand: sand, silt: silt, om: om, bd: bd)
    }
}

// MARK: - Real Elevation Service (Open-Meteo Elevation API - Free)

class RealElevationService: ElevationService {
    func fetchSlope(lat: Double, lon: Double) async throws -> Double {
        // Sample 3 points: center, north, east — to estimate slope gradient
        let delta = 0.001 // ~111 meters apart
        let urlString = "https://api.open-meteo.com/v1/elevation?latitude=\(lat),\(lat + delta),\(lat)&longitude=\(lon),\(lon),\(lon + delta)"

        guard let url = URL(string: urlString) else { throw ServiceError.invalidURL }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw ServiceError.networkError
        }

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let elevations = json["elevation"] as? [Double],
              elevations.count >= 3 else {
            throw ServiceError.parsingError
        }

        let e0 = elevations[0] // Center
        let eN = elevations[1] // North
        let eE = elevations[2] // East

        let distanceM = delta * 111_000 // Convert degrees to meters
        let slopeN = abs(eN - e0) / distanceM
        let slopeE = abs(eE - e0) / distanceM
        let avgSlope = (slopeN + slopeE) / 2.0
        let slopePercent = avgSlope * 100.0

        return min(slopePercent, 45.0) // Cap at 45%
    }
}

// MARK: - Fallback Mock Implementations (Used only if APIs fail)

class MockClimateService: ClimateService {
    func fetchClimateData(lat: Double, lon: Double) async throws -> (precip30: Double, precip7: Double, precip3d: Double, evap: Double, tempMax: Double, tempMin: Double) {
        let precip30 = Double.random(in: 40...160)
        let precip7 = Double.random(in: 5...50)
        let precip3d = Double.random(in: 0...20)
        let evap = Double.random(in: 30...80)
        let tempMax = Double.random(in: 25...40)
        let tempMin = Double.random(in: 5...18)
        return (precip30: precip30, precip7: precip7, precip3d: precip3d, evap: evap, tempMax: tempMax, tempMin: tempMin)
    }
}

class MockSoilService: SoilService {
    func fetchSoilData(lat: Double, lon: Double) async throws -> (clay: Double, sand: Double, silt: Double, om: Double?, bd: Double?) {
        let clay = Double.random(in: 10...50)
        let sand = Double.random(in: 15...65)
        let silt = 100.0 - clay - sand
        let om = Double.random(in: 1.0...6.0)
        let bd = Double.random(in: 1.1...1.7)
        return (clay: clay, sand: sand, silt: max(0, silt), om: om, bd: bd)
    }
}

class MockElevationService: ElevationService {
    func fetchSlope(lat: Double, lon: Double) async throws -> Double {
        return Double.random(in: 1...12)
    }
}

// MARK: - Resilient Service Wrappers (Real → Mock Fallback)

class ResilientClimateService: ClimateService {
    private let real = RealClimateService()
    private let fallback = MockClimateService()

    func fetchClimateData(lat: Double, lon: Double) async throws -> (precip30: Double, precip7: Double, precip3d: Double, evap: Double, tempMax: Double, tempMin: Double) {
        do {
            return try await real.fetchClimateData(lat: lat, lon: lon)
        } catch {
            print("⚠️ Climate API failed: \(error.localizedDescription). Using fallback.")
            return try await fallback.fetchClimateData(lat: lat, lon: lon)
        }
    }
}

class ResilientSoilService: SoilService {
    private let real = RealSoilService()
    private let fallback = MockSoilService()

    func fetchSoilData(lat: Double, lon: Double) async throws -> (clay: Double, sand: Double, silt: Double, om: Double?, bd: Double?) {
        do {
            return try await real.fetchSoilData(lat: lat, lon: lon)
        } catch {
            print("⚠️ Soil API failed: \(error.localizedDescription). Using fallback.")
            return try await fallback.fetchSoilData(lat: lat, lon: lon)
        }
    }
}

class ResilientElevationService: ElevationService {
    private let real = RealElevationService()
    private let fallback = MockElevationService()

    func fetchSlope(lat: Double, lon: Double) async throws -> Double {
        do {
            return try await real.fetchSlope(lat: lat, lon: lon)
        } catch {
            print("⚠️ Elevation API failed: \(error.localizedDescription). Using fallback.")
            return try await fallback.fetchSlope(lat: lat, lon: lon)
        }
    }
}

// MARK: - Location Manager

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var location: CLLocation?
    @Published var status: CLAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func requestLocation() {
        manager.requestLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        self.location = locations.last
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        self.status = manager.authorizationStatus
    }
}
