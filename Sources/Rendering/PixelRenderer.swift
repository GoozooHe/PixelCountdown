import AppKit
import CoreGraphics

// MARK: - 5x5 像素字体定义 (ASCII 子集)

struct PixelFont {

    static let charMap: [Character: [[Int]]] = [
        "A": [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [1,1,1,1,1],
            [1,0,0,0,1],
            [1,0,0,0,1]
        ],
        "B": [
            [1,1,1,1,0],
            [1,0,0,0,1],
            [1,1,1,1,0],
            [1,0,0,0,1],
            [1,1,1,1,0]
        ],
        "C": [
            [0,1,1,1,1],
            [1,0,0,0,0],
            [1,0,0,0,0],
            [1,0,0,0,0],
            [0,1,1,1,1]
        ],
        "D": [
            [1,1,1,1,0],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [1,1,1,1,0]
        ],
        "E": [
            [1,1,1,1,1],
            [1,0,0,0,0],
            [1,1,1,0,0],
            [1,0,0,0,0],
            [1,1,1,1,1]
        ],
        "F": [
            [1,1,1,1,1],
            [1,0,0,0,0],
            [1,1,1,0,0],
            [1,0,0,0,0],
            [1,0,0,0,0]
        ],
        "G": [
            [0,1,1,1,1],
            [1,0,0,0,0],
            [1,0,1,1,1],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ],
        "H": [
            [1,0,0,0,1],
            [1,0,0,0,1],
            [1,1,1,1,1],
            [1,0,0,0,1],
            [1,0,0,0,1]
        ],
        "I": [
            [1,1,1,1,1],
            [0,0,1,0,0],
            [0,0,1,0,0],
            [0,0,1,0,0],
            [1,1,1,1,1]
        ],
        "J": [
            [0,0,1,1,1],
            [0,0,0,1,0],
            [0,0,0,1,0],
            [1,0,0,1,0],
            [0,1,1,0,0]
        ],
        "K": [
            [1,0,0,0,1],
            [1,0,0,1,0],
            [1,1,1,0,0],
            [1,0,0,1,0],
            [1,0,0,0,1]
        ],
        "L": [
            [1,0,0,0,0],
            [1,0,0,0,0],
            [1,0,0,0,0],
            [1,0,0,0,0],
            [1,1,1,1,1]
        ],
        "M": [
            [1,0,0,0,1],
            [1,1,0,1,1],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [1,0,0,0,1]
        ],
        "N": [
            [1,0,0,0,1],
            [1,1,0,0,1],
            [1,0,1,0,1],
            [1,0,0,1,1],
            [1,0,0,0,1]
        ],
        "O": [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ],
        "P": [
            [1,1,1,1,0],
            [1,0,0,0,1],
            [1,1,1,1,0],
            [1,0,0,0,0],
            [1,0,0,0,0]
        ],
        "Q": [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [1,0,1,0,1],
            [0,1,1,1,1]
        ],
        "R": [
            [1,1,1,1,0],
            [1,0,0,0,1],
            [1,1,1,1,0],
            [1,0,0,1,0],
            [1,0,0,0,1]
        ],
        "S": [
            [0,1,1,1,1],
            [1,0,0,0,0],
            [0,1,1,1,0],
            [0,0,0,0,1],
            [1,1,1,1,0]
        ],
        "T": [
            [1,1,1,1,1],
            [0,0,1,0,0],
            [0,0,1,0,0],
            [0,0,1,0,0],
            [0,0,1,0,0]
        ],
        "U": [
            [1,0,0,0,1],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ],
        "V": [
            [1,0,0,0,1],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [0,1,0,1,0],
            [0,0,1,0,0]
        ],
        "W": [
            [1,0,0,0,1],
            [1,0,0,0,1],
            [1,0,0,0,1],
            [1,0,1,0,1],
            [1,1,0,1,1]
        ],
        "X": [
            [1,0,0,0,1],
            [0,1,0,1,0],
            [0,0,1,0,0],
            [0,1,0,1,0],
            [1,0,0,0,1]
        ],
        "Y": [
            [1,0,0,0,1],
            [0,1,0,1,0],
            [0,0,1,0,0],
            [0,0,1,0,0],
            [0,0,1,0,0]
        ],
        "Z": [
            [1,1,1,1,1],
            [0,0,0,1,0],
            [0,0,1,0,0],
            [0,1,0,0,0],
            [1,1,1,1,1]
        ],
        "0": [
            [0,1,1,1,0],
            [1,0,0,1,1],
            [1,0,1,0,1],
            [1,1,0,0,1],
            [0,1,1,1,0]
        ],
        "1": [
            [0,0,1,0,0],
            [0,1,1,0,0],
            [0,0,1,0,0],
            [0,0,1,0,0],
            [0,1,1,1,0]
        ],
        "2": [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [0,0,1,1,0],
            [0,1,0,0,0],
            [1,1,1,1,1]
        ],
        "3": [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [0,0,1,1,0],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ],
        "4": [
            [0,0,0,1,0],
            [0,0,1,1,0],
            [0,1,0,1,0],
            [1,1,1,1,1],
            [0,0,0,1,0]
        ],
        "5": [
            [1,1,1,1,1],
            [1,0,0,0,0],
            [1,1,1,1,0],
            [0,0,0,0,1],
            [1,1,1,1,0]
        ],
        "6": [
            [0,1,1,1,0],
            [1,0,0,0,0],
            [1,1,1,1,0],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ],
        "7": [
            [1,1,1,1,1],
            [0,0,0,0,1],
            [0,0,0,1,0],
            [0,0,1,0,0],
            [0,0,1,0,0]
        ],
        "8": [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [0,1,1,1,0],
            [1,0,0,0,1],
            [0,1,1,1,0]
        ],
        "9": [
            [0,1,1,1,0],
            [1,0,0,0,1],
            [0,1,1,1,1],
            [0,0,0,0,1],
            [0,1,1,1,0]
        ],
        ":": [
            [0,0,0,0,0],
            [0,0,1,0,0],
            [0,0,0,0,0],
            [0,0,1,0,0],
            [0,0,0,0,0]
        ],
        "!": [
            [0,0,1,0,0],
            [0,0,1,0,0],
            [0,0,1,0,0],
            [0,0,0,0,0],
            [0,0,1,0,0]
        ],
        " ": [
            [0,0,0,0,0],
            [0,0,0,0,0],
            [0,0,0,0,0],
            [0,0,0,0,0],
            [0,0,0,0,0]
        ],
        "-": [
            [0,0,0,0,0],
            [0,0,0,0,0],
            [1,1,1,1,1],
            [0,0,0,0,0],
            [0,0,0,0,0]
        ],
        ".": [
            [0,0,0,0,0],
            [0,0,0,0,0],
            [0,0,0,0,0],
            [0,0,0,0,0],
            [0,0,1,0,0]
        ],
        "已": [
            [1,0,1,1,1,0,1,1],
            [1,1,0,1,1,0,1,1],
            [1,0,1,1,1,0,1,1],
            [0,0,0,1,1,0,1,0],
            [0,1,1,1,1,1,1,1]
        ],
        "截": [
            [1,0,0,1,1,0,1,1,1],
            [1,1,0,1,1,0,0,0,1],
            [1,0,0,1,1,1,1,1,1],
            [0,1,1,1,0,0,0,0,1],
            [1,0,1,1,0,1,1,1,1]
        ],
        "任": [
            [1,1,1,1,1,0,1,1,1],
            [1,0,0,0,0,0,1,0,0],
            [1,1,1,1,1,0,1,1,1],
            [0,0,0,0,0,0,1,0,0],
            [1,1,1,1,1,0,1,1,1]
        ],
        "务": [
            [1,1,1,1,1,0,1,1],
            [1,0,0,0,1,0,1,0],
            [1,1,1,1,1,0,1,1],
            [0,0,0,0,1,0,1,0],
            [1,1,1,1,1,0,1,1]
        ]
    ]

    static func bitmap(for char: Character) -> [[Int]] {
        return charMap[char] ?? charMap[" "]!
    }
}

// MARK: - 像素文字渲染器

class PixelTextRenderer {

    let pixelSize: CGFloat
    var color: NSColor
    let shadowColor: NSColor

    init(pixelSize: CGFloat = 3.0, color: NSColor = .white, shadowColor: NSColor = .black) {
        self.pixelSize = pixelSize
        self.color = color
        self.shadowColor = shadowColor
    }

    func render(text: String, in context: CGContext, at origin: CGPoint) {
        let chars = Array(text)
        var offsetX: CGFloat = 0

        for char in chars {
            let bitmap = PixelFont.bitmap(for: char)
            let cols = bitmap[0].count

            for row in 0..<5 {
                for col in 0..<cols {
                    if bitmap[row][col] == 1 {
                        // 像素阴影
                        let shadowRect = CGRect(
                            x: origin.x + offsetX + CGFloat(col) * pixelSize + 1,
                            y: origin.y + CGFloat(4 - row) * pixelSize + 1,
                            width: pixelSize,
                            height: pixelSize
                        )
                        context.setFillColor(shadowColor.withAlphaComponent(0.5).cgColor)
                        context.fill(shadowRect)

                        // 像素本体
                        let pixelRect = CGRect(
                            x: origin.x + offsetX + CGFloat(col) * pixelSize,
                            y: origin.y + CGFloat(4 - row) * pixelSize,
                            width: pixelSize,
                            height: pixelSize
                        )
                        context.setFillColor(color.cgColor)
                        context.fill(pixelRect)
                    }
                }
            }

            offsetX += CGFloat(cols + 1) * pixelSize
        }
    }

    func width(for text: String) -> CGFloat {
        var totalCols = 0
        for char in text {
            let cols = PixelFont.bitmap(for: char)[0].count
            totalCols += cols + 1
        }
        return CGFloat(totalCols) * pixelSize
    }
}

// MARK: - 像素风燃烧进度条渲染器

class PixelFireProgressRenderer {

    struct Spark {
        var x: CGFloat       // 0.0 ~ 1.0 (相对进度条宽度)
        var y: CGFloat       // 0.0 ~ 1.0 (相对进度条高度)
        var vx: CGFloat
        var vy: CGFloat
        var life: CGFloat    // 1.0 = 刚生成，0.0 = 消亡
        var size: CGFloat
    }

    let barWidth: CGFloat
    let barHeight: CGFloat
    var color: NSColor
    let pixelSize: CGFloat = 3.0

    private var sparks: [Spark] = []
    private var frameCount: Int = 0

    init(barWidth: CGFloat, barHeight: CGFloat, color: NSColor) {
        self.barWidth = barWidth
        self.barHeight = barHeight
        self.color = color
    }

    func updateSparks(progress: CGFloat) {
        frameCount += 1

        // 在燃烧前沿（进度条右端）生成火星
        if progress > 0.02 && frameCount % 2 == 0 {
            let sparkCount = Int.random(in: 1...3)
            for _ in 0..<sparkCount {
                let spark = Spark(
                    x: progress * barWidth + CGFloat.random(in: -4...4),
                    y: barHeight / 2 + CGFloat.random(in: -barHeight/2...barHeight/2),
                    vx: CGFloat.random(in: -0.5...0.3),
                    vy: CGFloat.random(in: 0.8...2.5),
                    life: 1.0,
                    size: CGFloat.random(in: 2...4)
                )
                sparks.append(spark)
            }
        }

        // 更新所有火星
        for i in 0..<sparks.count {
            sparks[i].x += sparks[i].vx
            sparks[i].y += sparks[i].vy
            sparks[i].vy += 0.05 // 重力
            sparks[i].life -= 0.04
        }

        // 移除死亡火星
        sparks.removeAll { $0.life <= 0 }
    }

    func render(in context: CGContext, progress: CGFloat, isExpired: Bool) {
        let filledWidth = progress * barWidth
        let rows = max(1, Int(barHeight / pixelSize))

        // 绘制进度条底色（暗色背景）
        context.setFillColor(NSColor.black.withAlphaComponent(0.6).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: barWidth, height: barHeight))

        if isExpired {
            // 已截止：闪烁效果
            let flash = (frameCount / 8) % 2 == 0
            if flash {
                context.setFillColor(NSColor.red.withAlphaComponent(0.8).cgColor)
                context.fill(CGRect(x: 0, y: 0, width: barWidth, height: barHeight))
            }
        } else {
            // 正常：绘制填充的像素块
            let filledCols = max(0, Int(filledWidth / pixelSize))
            for row in 0..<rows {
                for col in 0..<filledCols {
                    let brightness = 1.0 - (CGFloat(row) / CGFloat(rows)) * 0.4
                    let alpha = CGFloat.random(in: 0.8...1.0)
                    context.setFillColor(color.withAlphaComponent(alpha * brightness).cgColor)
                    context.fill(CGRect(
                        x: CGFloat(col) * pixelSize,
                        y: CGFloat(row) * pixelSize,
                        width: pixelSize - 1,
                        height: pixelSize - 1
                    ))
                }
            }

            // 火星粒子
            for spark in sparks {
                let alpha = spark.life
                let sparkColor: NSColor
                if spark.life > 0.6 {
                    sparkColor = NSColor.white.withAlphaComponent(alpha)
                } else if spark.life > 0.3 {
                    sparkColor = NSColor.yellow.withAlphaComponent(alpha)
                } else {
                    sparkColor = color.withAlphaComponent(alpha)
                }
                context.setFillColor(sparkColor.cgColor)
                context.fill(CGRect(
                    x: spark.x - spark.size / 2,
                    y: spark.y - spark.size / 2,
                    width: spark.size,
                    height: spark.size
                ))
            }
        }

        // 边框
        context.setStrokeColor(NSColor.white.withAlphaComponent(0.3).cgColor)
        context.setLineWidth(1)
        context.stroke(CGRect(x: 0, y: 0, width: barWidth, height: barHeight))
    }
}
