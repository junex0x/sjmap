import MapKit
import SwiftUI

struct ContentView: View {
    @StateObject private var model = SimulationViewModel()
    var body: some View {
        TabView {
            NavigationStack { MapScreen(model: model) }
                .tabItem { Label("Vị trí", systemImage: "location.fill") }
            NavigationStack { PlacesScreen(model: model) }
                .tabItem { Label("Đã lưu", systemImage: "bookmark.fill") }
            NavigationStack { SettingsScreen(model: model) }
                .tabItem { Label("Cài đặt", systemImage: "gearshape.fill") }
            NavigationStack { DiagnosticsScreen(model: model) }
                .tabItem { Label("Chẩn đoán", systemImage: "waveform.path.ecg") }
        }
        .environment(\.locale, Locale(identifier: "vi"))
    }
}

struct MapScreen: View {
    @ObservedObject var model: SimulationViewModel
    var body: some View {
        VStack(spacing: 14) {
            Map(position: $model.camera) {
                Marker("Điểm mô phỏng", coordinate: model.coordinate)
            }
            .frame(minHeight: 300)
            .clipShape(RoundedRectangle(cornerRadius: 24))

            Picker("Chế độ di chuyển", selection: $model.mode) {
                ForEach(VietnameseTransportMode.allCases, id: \.self) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: model.mode) { _, _ in model.resetEngine() }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Tốc độ hành trình")
                    Spacer()
                    Text(String(format: "%.0f km/h", model.cruiseSpeedKmh)).bold()
                }
                Slider(value: $model.cruiseSpeedKmh,
                       in: model.mode.speedRangeKmh,
                       step: model.mode == .walking ? 0.5 : 1)
                HStack {
                    Text("Tốc độ hiện tại")
                    Spacer()
                    Text(model.speedState.displaySpeed)
                        .font(.title2.bold()).monospacedDigit()
                }
                Text(model.statusText).foregroundStyle(.secondary)
                Toggle("Dừng chờ giao thông tự nhiên", isOn: $model.trafficStops)
                Toggle("Dao động tốc độ tự nhiên", isOn: $model.naturalVariation)
            }
            .padding()
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))

            HStack {
                Button(model.isRunning ? "Tạm dừng" : "Bắt đầu") { model.toggleRunning() }
                    .buttonStyle(.borderedProminent)
                Button("Dừng và khôi phục", role: .destructive) { model.stop() }
                    .buttonStyle(.bordered)
            }
            Text("Chỉ kiểm thử trên thiết bị của bạn. Bản mã nguồn này không chứa chứng chỉ MFi hay khóa riêng.")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .padding()
        .navigationTitle("SJMap")
    }
}

struct PlacesScreen: View {
    @ObservedObject var model: SimulationViewModel
    var body: some View {
        List {
            Section("Địa điểm đã lưu") {
                if model.places.isEmpty { Text("Chưa có địa điểm đã lưu") }
                ForEach(model.places) { place in
                    Button(place.name) { model.select(place) }
                }
            }
            Section("Lộ trình") {
                Text("Lộ trình theo đường, vẽ tay, nhập/xuất GPX và sao lưu JSON được mô tả trong tài liệu tích hợp iReloc.")
            }
        }.navigationTitle("Đã lưu và lộ trình")
    }
}

struct SettingsScreen: View {
    @ObservedObject var model: SimulationViewModel
    var body: some View {
        Form {
            Section("Ngôn ngữ") {
                LabeledContent("Ngôn ngữ giao diện", value: "Tiếng Việt")
            }
            Section("Di chuyển") {
                Picker("Chế độ mặc định", selection: $model.mode) {
                    ForEach(VietnameseTransportMode.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                Toggle("Dừng chờ giao thông", isOn: $model.trafficStops)
                Toggle("Giảm tốc khi cua", isOn: $model.cornerSlowdown)
            }
            Section("Giới thiệu") {
                Text("SJMap dựa trên ý tưởng và giao diện chuỗi của iReloc mã nguồn mở, giấy phép AGPL-3.0. Không chứa chứng chỉ MFi, khóa riêng hoặc IPA chứa thông tin xác thực.")
            }
        }.navigationTitle("Cài đặt")
    }
}

struct DiagnosticsScreen: View {
    @ObservedObject var model: SimulationViewModel
    var body: some View {
        List {
            LabeledContent("Tốc độ", value: model.speedState.displaySpeed)
            LabeledContent("Gia tốc", value: String(format: "%.2f m/s²", model.speedState.accelerationMps2))
            LabeledContent("Trạng thái", value: model.statusText)
            Section("Nhật ký") {
                ForEach(model.logs, id: \.self) { Text($0).font(.footnote.monospaced()) }
            }
        }.navigationTitle("Chẩn đoán")
    }
}
