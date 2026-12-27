import AppIntents
import Foundation

struct StartSimulationIntent: AppIntent {
    static var title: LocalizedStringResource = "Bắt đầu vị trí mô phỏng"
    static var description = IntentDescription("Mở SJMap để bắt đầu kiểm thử vị trí trên thiết bị của bạn.")
    static var openAppWhenRun = true
    func perform() async throws -> some IntentResult { .result() }
}

struct StopSimulationIntent: AppIntent {
    static var title: LocalizedStringResource = "Dừng vị trí mô phỏng"
    static var description = IntentDescription("Mở SJMap để dừng mô phỏng và khôi phục vị trí thật.")
    static var openAppWhenRun = true
    func perform() async throws -> some IntentResult { .result() }
}

struct SJMapShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: StartSimulationIntent(), phrases: ["Bắt đầu vị trí mô phỏng trong \(.applicationName)"])
        AppShortcut(intent: StopSimulationIntent(), phrases: ["Dừng vị trí mô phỏng trong \(.applicationName)"])
    }
}
