import SwiftUI

struct ContentView: View {
    @ObservedObject var model: CountdownTaskModel

    var body: some View {
        VStack(spacing: 20) {
            // 标题
            HStack {
                Text("🔥 PixelCountdown")
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                Spacer()
            }

            Divider()

            // 任务名称
            VStack(alignment: .leading, spacing: 6) {
                Text("任务名称")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
                TextField("输入任务名称", text: $model.taskName)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 14, design: .monospaced))
                    .disabled(model.isRunning)
            }

            // 时长设置
            VStack(alignment: .leading, spacing: 6) {
                Text("持续时间")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)

                HStack(spacing: 12) {
                    HStack {
                        Text("分钟")
                            .font(.system(size: 12, design: .monospaced))
                            .frame(width: 40, alignment: .leading)
                        Stepper(value: $model.durationMinutes, in: 0...720) {
                            Text("\(model.durationMinutes)")
                                .font(.system(size: 14, design: .monospaced))
                                .frame(width: 50, alignment: .trailing)
                        }
                        .disabled(model.isRunning)
                    }

                    HStack {
                        Text("秒")
                            .font(.system(size: 12, design: .monospaced))
                            .frame(width: 40, alignment: .leading)
                        Stepper(value: $model.durationSeconds, in: 0...59) {
                            Text("\(model.durationSeconds)")
                                .font(.system(size: 14, design: .monospaced))
                                .frame(width: 50, alignment: .trailing)
                        }
                        .disabled(model.isRunning)
                    }
                }
            }

            // 颜色选择
            VStack(alignment: .leading, spacing: 6) {
                Text("进度条颜色")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 6), spacing: 8) {
                    ForEach(PixelColor.presets) { color in
                        Circle()
                            .fill(Color(nsColor: color.nsColor))
                            .frame(width: 28, height: 28)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: model.selectedColor.id == color.id ? 2 : 0)
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color.black.opacity(0.3), lineWidth: 1)
                            )
                            .onTapGesture {
                                if !model.isRunning {
                                    model.selectedColor = color
                                }
                            }
                    }
                }
            }

            Spacer()

            // 状态 & 按钮
            VStack(spacing: 12) {
                if model.isRunning {
                    Text(model.formattedRemaining)
                        .font(.system(size: 36, weight: .bold, design: .monospaced))
                        .foregroundColor(.primary)
                } else if model.isExpired {
                    Text("已截止！")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(.red)
                }

                HStack(spacing: 16) {
                    if model.isRunning {
                        Button(action: { model.stop() }) {
                            Text("停止")
                                .font(.system(size: 14, weight: .medium, design: .monospaced))
                                .frame(width: 100)
                        }
                        .buttonStyle(.bordered)
                    } else {
                        Button(action: { model.start() }) {
                            Text("开始")
                                .font(.system(size: 14, weight: .medium, design: .monospaced))
                                .frame(width: 100)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(model.durationMinutes == 0 && model.durationSeconds == 0)
                    }

                    if model.isExpired {
                        Button(action: { model.reset() }) {
                            Text("重置")
                                .font(.system(size: 14, weight: .medium, design: .monospaced))
                                .frame(width: 100)
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
        }
        .padding(24)
        .frame(width: 400, height: 360)
    }
}
