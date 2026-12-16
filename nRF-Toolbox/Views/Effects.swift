import SwiftUI

struct LivingGradient: View {

    let colors: [Color]
    var speed: Double = 0.25

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            let t = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate * speed
            MeshGradient(
                width: 3,
                height: 3,
                points: points(t),
                colors: meshColors
            )
        }
    }

    private var meshColors: [Color] {
        let a = colors[safe: 0] ?? .accentColor
        let b = colors[safe: 1] ?? a
        let c = colors[safe: 2] ?? b
        return [
            a, b, c,
            b, a, c,
            c, b, a
        ]
    }

    private func points(_ t: Double) -> [SIMD2<Float>] {
        func wobble(_ phase: Double, _ amount: Double = 0.12) -> Float {
            Float(sin(t + phase) * amount)
        }
        return [
            [0, 0], [0.5 + wobble(0.3), 0], [1, 0],
            [0, 0.5 + wobble(1.7)], [0.5 + wobble(2.1, 0.18), 0.5 + wobble(0.9, 0.18)], [1, 0.5 + wobble(3.1)],
            [0, 1], [0.5 + wobble(4.2), 1], [1, 1]
        ]
    }
}

extension Array {

    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

struct SonarView: View {

    var tint: Color = .nordicBlue
    var symbol: String = "dot.radiowaves.left.and.right"
    var isActive: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            ForEach(0..<4, id: \.self) { i in
                Circle()
                    .stroke(Color.glassStroke, style: StrokeStyle(lineWidth: 0.75, dash: i % 2 == 0 ? [] : [2, 4]))
                    .scaleEffect(0.4 + Double(i) * 0.2)
            }
            TimelineView(.animation(minimumInterval: 1 / 60, paused: !isActive || reduceMotion)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                ZStack {
                    AngularGradient(colors: [Color.nordicGlow.opacity(0.45), .clear, .clear, .clear], center: .center)
                        .clipShape(Circle())
                        .rotationEffect(.degrees((t * 90).truncatingRemainder(dividingBy: 360)))
                        .opacity(reduceMotion ? 0 : 1)
                    ForEach(0..<3, id: \.self) { i in
                        let progress = ((t / 2.4) + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                        Circle()
                            .stroke(Color.nordicGlow.opacity(0.6 * (1 - progress)), lineWidth: 1.5)
                            .scaleEffect(0.32 + progress * 0.68)
                    }
                }
            }
            ChipGlyph(image: Image(systemName: symbol), tint: tint, size: 54, scale: 0.5)
                .shadow(color: tint.opacity(0.6), radius: 14)
                .symbolEffect(.variableColor.iterative, options: .repeating, isActive: isActive && !reduceMotion)
        }
        .accessibilityHidden(true)
    }
}

struct SignalBars: View {

    let rssi: Int

    private var level: Int {
        switch rssi {
        case let r where r >= -60: 4
        case let r where r >= -70: 3
        case let r where r >= -80: 2
        case let r where r >= -95: 1
        default: 0
        }
    }

    private var tint: Color {
        switch level {
        case 4, 3: .green
        case 2: .nordicSun
        default: .nordicFall
        }
    }

    var body: some View {
        VStack(alignment: .trailing, spacing: 3) {
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(0..<4, id: \.self) { i in
                    Capsule(style: .continuous)
                        .fill(i < level ? AnyShapeStyle(tint.gradient) : AnyShapeStyle(Color.white.opacity(0.14)))
                        .frame(width: 4, height: CGFloat(5 + i * 3))
                }
            }
            .animation(.snappy, value: level)
            Text("\(rssi) dBm")
                .font(.system(size: 9, weight: .medium, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Color.inkMuted)
                .contentTransition(.numericText(value: Double(rssi)))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Signal strength \(rssi) dBm")
    }
}

struct PulseDot: View {

    var tint: Color = .green
    var isActive: Bool = true

    @State private var animate = false

    var body: some View {
        Circle()
            .fill(tint)
            .frame(width: 8, height: 8)
            .background {
                Circle()
                    .fill(tint.opacity(0.5))
                    .animation(animate && isActive ? .easeOut(duration: 1.4).repeatForever(autoreverses: false) : .default) {
                        $0.scaleEffect(animate && isActive ? 2.4 : 1)
                            .opacity(animate && isActive ? 0 : 0.8)
                    }
            }
            .onAppear { animate = true }
            .accessibilityHidden(true)
    }
}

struct GlassCapsule<Content: View>: View {

    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.1), in: Capsule(style: .continuous))
            .overlay(Capsule(style: .continuous).strokeBorder(Color.glassStroke, lineWidth: 0.75))
    }
}

struct PressableCardStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
