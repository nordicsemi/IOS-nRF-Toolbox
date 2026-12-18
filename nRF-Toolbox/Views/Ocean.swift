import SwiftUI

struct OceanBackground: View {

    var glow: Color = .nordicBlue
    var showsTraces = true

    var body: some View {
        ZStack {
            LinearGradient(
                stops: [
                    .init(color: .oceanDeep, location: 0),
                    .init(color: .oceanMid, location: 0.45),
                    .init(color: .oceanShallow, location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            RadialGradient(colors: [glow.opacity(0.22), .clear], center: .bottom, startRadius: 0, endRadius: 520)

            RadialGradient(colors: [Color.nordicBlueslate.opacity(0.35), .clear], center: .topLeading, startRadius: 0, endRadius: 420)

            if showsTraces {
                CircuitTraces()
                    .opacity(0.9)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

struct CircuitTraces: View {

    var color: Color = Color(red: 0.62, green: 0.84, blue: 1.0)
    var spacing: CGFloat = 26

    var body: some View {
        Canvas(rendersAsynchronously: true) { context, size in
            var dots = Path()
            let cols = Int(size.width / spacing) + 1
            let rows = Int(size.height / spacing) + 1
            for r in 0..<rows {
                for c in 0..<cols where (r + c) % 2 == 0 {
                    let p = CGPoint(x: CGFloat(c) * spacing, y: CGFloat(r) * spacing)
                    dots.addEllipse(in: CGRect(x: p.x - 0.6, y: p.y - 0.6, width: 1.2, height: 1.2))
                }
            }
            context.fill(dots, with: .color(color.opacity(0.07)))

            var rng = SeededGenerator(seed: 0x00A9CE)
            var traces = Path()
            var vias = Path()
            let traceCount = Int((size.width * size.height) / 18000) + 6
            for _ in 0..<traceCount {
                var x = CGFloat(Int.random(in: 0...cols, using: &rng)) * spacing
                var y = CGFloat(Int.random(in: 0...rows, using: &rng)) * spacing
                traces.move(to: CGPoint(x: x, y: y))
                vias.addEllipse(in: CGRect(x: x - 2.5, y: y - 2.5, width: 5, height: 5))
                let segments = Int.random(in: 2...4, using: &rng)
                var horizontal = Bool.random(using: &rng)
                for _ in 0..<segments {
                    let length = CGFloat(Int.random(in: 1...4, using: &rng)) * spacing
                    let sign: CGFloat = Bool.random(using: &rng) ? 1 : -1
                    if horizontal {
                        x += length * sign
                    } else {
                        y += length * sign
                    }
                    traces.addLine(to: CGPoint(x: x, y: y))
                    let diagonal = spacing * 0.5
                    x += diagonal * sign
                    y += diagonal
                    traces.addLine(to: CGPoint(x: x, y: y))
                    horizontal.toggle()
                }
                vias.addEllipse(in: CGRect(x: x - 2.5, y: y - 2.5, width: 5, height: 5))
            }
            context.stroke(traces, with: .color(color.opacity(0.06)), style: StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round))
            context.stroke(vias, with: .color(color.opacity(0.09)), lineWidth: 1)
        }
        .allowsHitTesting(false)
    }
}

struct SeededGenerator: RandomNumberGenerator {

    private var state: UInt64

    init(seed: UInt64) {
        state = seed &+ 0x9E3779B97F4A7C15
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

struct GlassRowBackground: View {

    var body: some View {
        Color.glassFill
    }
}

struct OceanScreenModifier: ViewModifier {

    var glow: Color = .nordicBlue
    var showsBackground = true

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background {
                if showsBackground {
                    OceanBackground(glow: glow)
                }
            }
            .listRowBackground(GlassRowBackground())
            .listRowSeparatorTint(Color.glassStroke)
            .listSectionSeparatorTint(Color.glassStroke)
            .toolbarBackground(.hidden, for: .navigationBar)
    }
}

extension View {

    func oceanScreen(glow: Color = .nordicBlue) -> some View {
        modifier(OceanScreenModifier(glow: glow))
    }

    func oceanListStyle() -> some View {
        modifier(OceanScreenModifier(showsBackground: false))
    }

    func oceanSheet() -> some View {
        presentationBackground {
            OceanBackground(showsTraces: false)
        }
        .presentationCornerRadius(34)
        .presentationDragIndicator(.visible)
    }

    func floatingActionRow() -> some View {
        listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 4, leading: 8, bottom: 4, trailing: 8))
            .listRowSeparator(.hidden)
    }

    func glassRows() -> some View {
        listRowBackground(GlassRowBackground())
    }
}

struct PrimaryCapsuleButtonStyle: ButtonStyle {

    var tint: Color = .nordicBlue
    var showsGlow = true

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background {
                Capsule(style: .continuous)
                    .fill(LinearGradient(colors: [tint.mix(with: .white, by: 0.15), tint.mix(with: .black, by: 0.1)], startPoint: .top, endPoint: .bottom))
                    .overlay(Capsule(style: .continuous).strokeBorder(.white.opacity(0.25), lineWidth: 0.75))
                    .shadow(color: tint.opacity(showsGlow ? (configuration.isPressed ? 0.13 : 0.28) : 0), radius: 7, y: 2.5)
            }
            .opacity(isEnabled ? 1 : 0.45)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct GlassCapsuleButtonStyle: ButtonStyle {

    var tint: Color = .white
    var isSelected = false

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(tint == .white ? Color.white : tint.mix(with: .white, by: 0.3))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background {
                Capsule(style: .continuous)
                    .fill(isSelected ? Color.nordicBlue.opacity(0.45) : (tint == .white ? Color.white.opacity(0.08) : tint.opacity(0.16)))
                    .overlay(Capsule(style: .continuous).strokeBorder(tint == .white ? Color.glassStroke : tint.opacity(0.35), lineWidth: 0.75))
            }
            .opacity(isEnabled ? 1 : 0.45)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct GlowCurve: Shape {

    let values: [Double]
    var range: ClosedRange<Double>?

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard values.count > 1 else { return path }
        let points = Self.points(values, range: range, in: rect)
        path.move(to: points[0])
        for i in 1..<points.count {
            let p0 = points[i - 1]
            let p1 = points[i]
            let mid = (p1.x - p0.x) / 2
            path.addCurve(to: p1, control1: CGPoint(x: p0.x + mid, y: p0.y), control2: CGPoint(x: p1.x - mid, y: p1.y))
        }
        return path
    }

    static func points(_ values: [Double], range: ClosedRange<Double>?, in rect: CGRect) -> [CGPoint] {
        let lo = range?.lowerBound ?? (values.min() ?? 0)
        let hi = range?.upperBound ?? (values.max() ?? 1)
        let span = max(hi - lo, 0.0001)
        let step = rect.width / CGFloat(max(values.count - 1, 1))
        return values.enumerated().map { index, value in
            CGPoint(x: rect.minX + CGFloat(index) * step,
                    y: rect.maxY - CGFloat((value - lo) / span) * rect.height)
        }
    }
}

struct GlowCurveFill: Shape {

    let values: [Double]
    var range: ClosedRange<Double>?

    func path(in rect: CGRect) -> Path {
        var path = GlowCurve(values: values, range: range).path(in: rect)
        guard values.count > 1 else { return path }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY + 400))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY + 400))
        path.closeSubpath()
        return path
    }
}

struct GlowCurveView: View {

    let values: [Double]
    var range: ClosedRange<Double>?
    var tint: Color = .nordicGlow
    var lineWidth: CGFloat = 3

    var body: some View {
        GeometryReader { proxy in
            let rect = CGRect(origin: .zero, size: proxy.size).insetBy(dx: 0, dy: 8)
            let points = GlowCurve.points(values, range: range, in: rect)
            ZStack(alignment: .topLeading) {
                GlowCurveFill(values: values, range: range)
                    .fill(LinearGradient(colors: [tint.opacity(0.42), tint.opacity(0.05)], startPoint: .top, endPoint: .bottom))
                    .frame(width: rect.width, height: rect.height)
                    .offset(y: rect.minY)
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
                    .clipped()
                GlowCurve(values: values, range: range)
                    .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                    .shadow(color: tint.opacity(0.7), radius: 6)
                    .frame(width: rect.width, height: rect.height)
                    .offset(y: rect.minY)
                if let last = points.last {
                    Circle()
                        .fill(.white)
                        .frame(width: 10, height: 10)
                        .overlay(Circle().stroke(tint, lineWidth: 3))
                        .shadow(color: tint, radius: 8)
                        .position(last)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

struct NavCapsule: View {

    let title: String
    var systemImage: String?
    var tint: Color = .nordicGlow

    var body: some View {
        HStack(spacing: 7) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(tint)
            }
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background {
            Capsule(style: .continuous)
                .fill(Color.glassFill)
                .overlay(Capsule(style: .continuous).strokeBorder(Color.glassStroke, lineWidth: 0.75))
        }
        .accessibilityAddTraits(.isHeader)
    }
}

extension View {

    func oceanNavigationTitle(_ title: String, systemImage: String? = nil, tint: Color = .nordicGlow) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    NavCapsule(title: title, systemImage: systemImage, tint: tint)
                }
            }
    }
}
