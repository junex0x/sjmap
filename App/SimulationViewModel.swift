import Combine
import CoreLocation
import MapKit
import SwiftUI

struct SavedPlace: Identifiable, Codable {
    var id = UUID()
    var name: String
    var latitude: Double
    var longitude: Double
}

@MainActor
final class SimulationViewModel: ObservableObject {
    @Published var mode: VietnameseTransportMode = .motorbike
    @Published var cruiseSpeedKmh: Double = 35
    @Published var trafficStops = true
    @Published var naturalVariation = true
    @Published var cornerSlowdown = true
    @Published var isRunning = false
    @Published var speedState = RealisticSpeedState()
    @Published var coordinate = CLLocationCoordinate2D(latitude: 10.7769, longitude: 106.7009)
    @Published var camera: MapCameraPosition = .region(
        MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 10.7769, longitude: 106.7009),
                           span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)))
    @Published var places: [SavedPlace] = []
    @Published var logs: [String] = ["Sẵn sàng kiểm thử trên thiết bị của bạn."]

    private var engine = RealisticSpeedEngine(mode: .motorbike)
    private var timer: Timer?
    private var headingDegrees = 45.0

    var statusText: String {
        if speedState.stopRemaining > 0 { return "Đang dừng chờ" }
        if !isRunning { return "Sẵn sàng" }
        if speedState.accelerationMps2 > 0.15 { return "Đang tăng tốc" }
        if speedState.accelerationMps2 < -0.15 { return "Đang giảm tốc" }
        return "Đang di chuyển ổn định"
    }

    func resetEngine() {
        cruiseSpeedKmh = min(mode.speedRangeKmh.upperBound,
                             max(mode.speedRangeKmh.lowerBound, cruiseSpeedKmh))
        engine = RealisticSpeedEngine(mode: mode, cruiseSpeedKmh: cruiseSpeedKmh,
                                      trafficStopsEnabled: trafficStops)
        speedState = RealisticSpeedState()
    }

    func toggleRunning() {
        isRunning.toggle()
        if isRunning {
            resetEngine()
            timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
                Task { @MainActor in self?.tick() }
            }
            logs.insert("Bắt đầu \(mode.title) ở \(Int(cruiseSpeedKmh)) km/h.", at: 0)
        } else {
            timer?.invalidate(); timer = nil
            logs.insert("Đã tạm dừng.", at: 0)
        }
    }

    func stop() {
        isRunning = false
        timer?.invalidate(); timer = nil
        speedState = RealisticSpeedState()
        logs.insert("Đã dừng và khôi phục trạng thái sẵn sàng.", at: 0)
    }

    func select(_ place: SavedPlace) {
        coordinate = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
    }

    private func tick() {
        // Góc cua mẫu để giao diện thể hiện giảm tốc trước cua; bản tích hợp lấy từ lộ trình thật.
        let turn = cornerSlowdown && Int(speedState.elapsed) % 45 > 38 ? 70.0 : 0.0
        let distance = turn > 0 ? 45.0 : Double.infinity
        engine.cruiseSpeedKmh = cruiseSpeedKmh
        engine.trafficStopsEnabled = trafficStops
        engine.advance(state: &speedState, dt: 0.25,
                       turnDegrees: turn, distanceToTurnMeters: distance)
        let meters = speedState.speedMps * 0.25
        let rad = headingDegrees * .pi / 180
        coordinate.latitude += meters * cos(rad) / 111_320
        coordinate.longitude += meters * sin(rad) / (111_320 * max(0.01, cos(coordinate.latitude * .pi / 180)))
    }
}
