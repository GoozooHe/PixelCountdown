import Foundation
import Combine
import AppKit

struct PixelColor: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let hex: String
    let nsColor: NSColor

    static let presets: [PixelColor] = [
        PixelColor(name: "火焰红", hex: "#FF4136", nsColor: NSColor(red: 1.0, green: 0.255, blue: 0.212, alpha: 1.0)),
        PixelColor(name: "熔岩橙", hex: "#FF851B", nsColor: NSColor(red: 1.0, green: 0.522, blue: 0.106, alpha: 1.0)),
        PixelColor(name: "电光蓝", hex: "#0074D9", nsColor: NSColor(red: 0.0, green: 0.455, blue: 0.851, alpha: 1.0)),
        PixelColor(name: "毒液绿", hex: "#2ECC40", nsColor: NSColor(red: 0.180, green: 0.800, blue: 0.251, alpha: 1.0)),
        PixelColor(name: "暗黑紫", hex: "#B10DC9", nsColor: NSColor(red: 0.694, green: 0.051, blue: 0.788, alpha: 1.0)),
        PixelColor(name: "荧光黄", hex: "#FFDC00", nsColor: NSColor(red: 1.0, green: 0.863, blue: 0.0, alpha: 1.0)),
    ]
}

class CountdownTaskModel: ObservableObject {

    // MARK: - 任务配置

    @Published var taskName: String = "默认任务"
    @Published var durationMinutes: Int = 5
    @Published var durationSeconds: Int = 0
    @Published var selectedColor: PixelColor = PixelColor.presets[0]

    // MARK: - 运行时状态

    @Published private(set) var isRunning: Bool = false
    @Published private(set) var isExpired: Bool = false
    @Published private(set) var remainingSeconds: Int = 0
    @Published private(set) var progress: Double = 0.0 // 0.0 ~ 1.0，1.0 = 刚启动，0.0 = 结束

    private var timer: Timer?
    private var startDate: Date?
    private var totalSeconds: Int = 0

    // MARK: - 任务控制

    func start() {
        guard !isRunning else { return }

        let total = durationMinutes * 60 + durationSeconds
        guard total > 0 else { return }

        totalSeconds = total
        remainingSeconds = total
        startDate = Date()
        isExpired = false

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.current.add(timer!, forMode: .common)

        isRunning = true
        progress = 1.0
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isExpired = false
        progress = 1.0
        remainingSeconds = 0
        startDate = nil
    }

    func reset() {
        stop()
        isExpired = false
    }

    // MARK: - 时间更新

    private func tick() {
        guard let start = startDate else { return }

        let elapsed = Date().timeIntervalSince(start)
        let remaining = max(0, Double(totalSeconds) - elapsed)

        remainingSeconds = Int(remaining)
        progress = remaining / Double(totalSeconds)

        if remaining <= 0 {
            timer?.invalidate()
            timer = nil
            isRunning = false
            isExpired = true
            progress = 0.0
            remainingSeconds = 0
        }
    }

    var formattedRemaining: String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}
