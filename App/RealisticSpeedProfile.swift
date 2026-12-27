import Foundation

/// Bổ sung cho iReloc (AGPL-3.0, nguồn gốc copymuse/iReloc).
/// Chỉ dùng để kiểm thử trên thiết bị của chính người dùng.
public enum VietnameseTransportMode: String, CaseIterable, Codable, Sendable {
    case walking, motorbike, car
    public var title: String {
        switch self {
        case .walking: return "Đi bộ"
        case .motorbike: return "Xe máy"
        case .car: return "Ô tô"
        }
    }
    public var defaultSpeedKmh: Double {
        switch self { case .walking: return 5; case .motorbike: return 35; case .car: return 50 }
    }
    public var speedRangeKmh: ClosedRange<Double> {
        switch self { case .walking: return 2...10; case .motorbike: return 10...80; case .car: return 10...120 }
    }
    public var accelerationMps2: Double {
        switch self { case .walking: return 0.8; case .motorbike: return 2.2; case .car: return 2.8 }
    }
    public var decelerationMps2: Double {
        switch self { case .walking: return 1.0; case .motorbike: return 3.2; case .car: return 3.8 }
    }
    public var jerkMps3: Double {
        switch self { case .walking: return 1.5; case .motorbike: return 3.5; case .car: return 4.5 }
    }
    public var naturalVariation: Double {
        switch self { case .walking: return 0.08; case .motorbike: return 0.06; case .car: return 0.05 }
    }
    public func cornerSpeedFactor(turnDegrees: Double) -> Double {
        let t = min(180, max(0, turnDegrees))
        let sharp: Double
        switch self { case .walking: sharp = 0.60; case .motorbike: sharp = 0.42; case .car: sharp = 0.35 }
        if t <= 15 { return 1 }
        if t >= 90 { return sharp }
        return 1 - (1 - sharp) * ((t - 15) / 75)
    }
}

public struct RealisticSpeedState: Equatable, Sendable {
    public var speedMps: Double = 0
    public var accelerationMps2: Double = 0
    public var elapsed: Double = 0
    public var stopRemaining: Double = 0
    public var speedKmh: Double { speedMps * 3.6 }
    public var displaySpeed: String { String(format: "%.1f km/h", speedKmh) }
}

public struct RealisticSpeedEngine: Sendable {
    public var mode: VietnameseTransportMode
    public var cruiseSpeedKmh: Double
    public var trafficStopsEnabled: Bool
    private var nextStopAt: Double
    private var seed: UInt64

    public init(mode: VietnameseTransportMode, cruiseSpeedKmh: Double? = nil,
                trafficStopsEnabled: Bool = true, seed: UInt64 = 0x9E3779B97F4A7C15) {
        self.mode = mode
        self.cruiseSpeedKmh = min(mode.speedRangeKmh.upperBound,
                                  max(mode.speedRangeKmh.lowerBound, cruiseSpeedKmh ?? mode.defaultSpeedKmh))
        self.trafficStopsEnabled = trafficStopsEnabled
        self.seed = seed
        self.nextStopAt = mode == .walking ? 240 : 75
    }

    private mutating func randomUnit() -> Double {
        seed ^= seed << 13; seed ^= seed >> 7; seed ^= seed << 17
        return Double(seed >> 11) / Double(1 << 53)
    }

    /// Cập nhật mỗi 0,2–1 giây. turnDegrees là góc cua sắp tới; distanceToTurnMeters giúp giảm tốc trước cua.
    public mutating func advance(state: inout RealisticSpeedState, dt rawDt: Double,
                                 turnDegrees: Double = 0, distanceToTurnMeters: Double = .infinity) {
        let dt = min(2, max(0, rawDt))
        guard dt > 0 else { return }
        state.elapsed += dt

        if trafficStopsEnabled, state.stopRemaining <= 0, state.elapsed >= nextStopAt, state.speedMps > 0.5 {
            state.stopRemaining = mode == .walking ? 4 + randomUnit() * 6 : 6 + randomUnit() * 14
            nextStopAt = state.elapsed + (mode == .walking ? 180 + randomUnit() * 180 : 55 + randomUnit() * 85)
        }

        var targetKmh = cruiseSpeedKmh
        // Dao động tự nhiên chậm, không nhảy số đột ngột.
        let wave = sin(state.elapsed * 0.23) * 0.6 + sin(state.elapsed * 0.071 + 1.7) * 0.4
        targetKmh *= 1 + wave * mode.naturalVariation

        // Giảm tốc trước cua theo khoảng cách phanh.
        let cornerTargetKmh = cruiseSpeedKmh * mode.cornerSpeedFactor(turnDegrees: turnDegrees)
        if distanceToTurnMeters.isFinite {
            let brakingDistance = max(8, state.speedMps * state.speedMps / (2 * mode.decelerationMps2))
            if distanceToTurnMeters <= brakingDistance {
                let ratio = max(0, distanceToTurnMeters / brakingDistance)
                targetKmh = min(targetKmh, cornerTargetKmh + (cruiseSpeedKmh - cornerTargetKmh) * ratio)
            }
        }

        if state.stopRemaining > 0 {
            state.stopRemaining = max(0, state.stopRemaining - dt)
            targetKmh = 0
        }
        targetKmh = min(mode.speedRangeKmh.upperBound, max(0, targetKmh))
        let targetMps = targetKmh / 3.6

        // Giới hạn gia tốc và độ giật để tăng/giảm tốc mượt như thật.
        let desiredAcceleration: Double
        if targetMps > state.speedMps {
            desiredAcceleration = min(mode.accelerationMps2, (targetMps - state.speedMps) / max(dt, 0.2))
        } else {
            desiredAcceleration = max(-mode.decelerationMps2, (targetMps - state.speedMps) / max(dt, 0.2))
        }
        let maxDelta = mode.jerkMps3 * dt
        state.accelerationMps2 += min(maxDelta, max(-maxDelta, desiredAcceleration - state.accelerationMps2))
        state.speedMps = max(0, state.speedMps + state.accelerationMps2 * dt)
        if targetMps == 0, state.speedMps < 0.08 {
            state.speedMps = 0
            state.accelerationMps2 = 0
        }
        let cap = mode.speedRangeKmh.upperBound / 3.6
        if state.speedMps > cap { state.speedMps = cap }
    }
}
