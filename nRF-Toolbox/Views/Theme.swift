import SwiftUI

enum Theme {

    static let cardRadius: CGFloat = 24
    static let tileRadius: CGFloat = 8
    static let cardPadding: CGFloat = 16
}

extension Color {

    static let oceanDeep = Color(red: 0.012, green: 0.047, blue: 0.086)
    static let oceanMid = Color(red: 0.024, green: 0.114, blue: 0.200)
    static let oceanShallow = Color(red: 0.020, green: 0.235, blue: 0.333)
    static let glassFill = Color(red: 0.067, green: 0.169, blue: 0.255).opacity(0.62)
    static let glassFillStrong = Color(red: 0.067, green: 0.169, blue: 0.255).opacity(0.92)
    static let glassStroke = Color(red: 0.62, green: 0.84, blue: 1.0).opacity(0.14)
    static let glassHighlight = Color(red: 0.62, green: 0.84, blue: 1.0).opacity(0.07)
    static let inkMuted = Color(red: 0.86, green: 0.93, blue: 0.98).opacity(0.66)
    static let inkFaint = Color(red: 0.86, green: 0.93, blue: 0.98).opacity(0.40)
    static let nordicGlow = Color(red: 0.45, green: 0.86, blue: 0.97)
    static let nordicSand = Color(red: 1.0, green: 0.82, blue: 0.45)
}

struct ChipPins: View {

    let count: Int
    let tint: Color
    var length: CGFloat = 3

    var body: some View {
        HStack {
            pins
            Spacer(minLength: 0)
            pins
        }
        .accessibilityHidden(true)
    }

    private var pins: some View {
        VStack(spacing: 0) {
            ForEach(0..<count, id: \.self) { index in
                if index > 0 { Spacer(minLength: 0) }
                RoundedRectangle(cornerRadius: 0.5)
                    .fill(tint.opacity(0.55))
                    .frame(width: length, height: 1.5)
            }
        }
    }
}

struct IconTile: View {

    let systemName: String
    var tint: Color = .accentColor
    var size: CGFloat = 30

    var body: some View {
        ChipGlyph(image: Image(systemName: systemName), tint: tint, size: size)
    }
}

struct ChipGlyph: View {

    let image: Image
    let tint: Color
    var size: CGFloat = 30
    var scale: CGFloat = 0.5
    var crossfadeSymbol: String?

    init(image: Image, tint: Color, size: CGFloat = 30, scale: CGFloat = 0.5) {
        self.image = image
        self.tint = tint
        self.size = size
        self.scale = scale
        self.crossfadeSymbol = nil
    }

    init(crossfadeSymbol: String, tint: Color, size: CGFloat = 30, scale: CGFloat = 0.5) {
        self.image = Image(systemName: crossfadeSymbol)
        self.tint = tint
        self.size = size
        self.scale = scale
        self.crossfadeSymbol = crossfadeSymbol
    }

    var body: some View {
        let light = tint.mix(with: .white, by: 0.35)
        glyph
            .foregroundStyle(LinearGradient(colors: [light, tint], startPoint: .top, endPoint: .bottom))
            .frame(width: size, height: size)
            .background {
                RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                    .fill(
                        LinearGradient(colors: [tint.opacity(0.30), tint.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                            .strokeBorder(
                                LinearGradient(colors: [light.opacity(0.55), tint.opacity(0.15)], startPoint: .top, endPoint: .bottom),
                                lineWidth: 0.75
                            )
                    }
            }
            .background {
                ChipPins(count: size >= 40 ? 4 : 3, tint: tint, length: max(2, size * 0.09))
                    .padding(.vertical, size * 0.24)
                    .frame(width: size + max(2, size * 0.09) * 2, height: size)
            }
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var glyph: some View {
        if let crossfadeSymbol {
            ZStack {
                Image(systemName: crossfadeSymbol)
                    .resizable()
                    .scaledToFit()
                    .fontWeight(.semibold)
                    .id(crossfadeSymbol)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.88)).animation(.smooth(duration: 0.25).delay(0.16)),
                        removal: .opacity.animation(.easeOut(duration: 0.14))
                    ))
            }
            .frame(width: size * scale, height: size * scale)
        } else {
            image
                .resizable()
                .scaledToFit()
                .fontWeight(.semibold)
                .frame(width: size * scale, height: size * scale)
        }
    }
}

struct TileLabel: View {

    let title: LocalizedStringKey
    let systemImage: String
    var tint: Color = .accentColor

    var body: some View {
        Label {
            Text(title)
        } icon: {
            IconTile(systemName: systemImage, tint: tint)
        }
    }
}

struct Card<Content: View>: View {

    var padding: CGFloat = Theme.cardPadding
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard()
    }
}

struct GlassCardModifier: ViewModifier {

    var radius: CGFloat = Theme.cardRadius
    var strong = false

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(strong ? Color.glassFillStrong : Color.glassFill)
                    .overlay {
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(LinearGradient(colors: [Color.glassHighlight, .clear], startPoint: .top, endPoint: .center))
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .strokeBorder(Color.glassStroke, lineWidth: 0.75)
                    }
            }
    }
}

extension View {

    func glassCard(radius: CGFloat = Theme.cardRadius, strong: Bool = false) -> some View {
        modifier(GlassCardModifier(radius: radius, strong: strong))
    }

    func listCardRow() -> some View {
        listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
    }

    func chartCardStyle() -> some View {
        padding(.vertical, 4)
    }
}

struct StatTile: View {

    let title: String
    let value: String
    var unit: String?
    var systemImage: String?
    var tint: Color = .accentColor
    var compact: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(tint.mix(with: .white, by: 0.2))
                }

                Text(title.uppercased())
                    .font(.caption2.weight(.semibold))
                    .tracking(0.6)
                    .foregroundStyle(Color.inkMuted)
                    .lineLimit(1)
            }

            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(compact ? .headline.weight(.semibold) : .system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .minimumScaleFactor(0.6)
                    .lineLimit(compact ? 2 : 1)

                if let unit {
                    Text(unit)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.inkMuted)
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.045))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.glassStroke, lineWidth: 0.75)
                }
                .overlay(alignment: .topTrailing) {
                    CornerMark()
                        .stroke(tint.opacity(0.5), lineWidth: 1)
                        .frame(width: 7, height: 7)
                        .padding(7)
                }
        }
        .accessibilityElement(children: .combine)
    }
}

struct CornerMark: Shape {

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return path
    }
}

struct StatusPill: View {

    let text: LocalizedStringKey
    var systemImage: String?
    var tint: Color = .accentColor

    var body: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage)
            }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(tint.mix(with: .white, by: 0.3))
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background {
            Capsule(style: .continuous)
                .fill(tint.opacity(0.18))
                .overlay(Capsule(style: .continuous).strokeBorder(tint.opacity(0.35), lineWidth: 0.75))
        }
    }
}

struct SilkscreenLabel: View {

    let text: String
    var tint: Color = .inkFaint

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 10, weight: .semibold, design: .monospaced))
            .tracking(0.8)
            .foregroundStyle(tint)
            .lineLimit(1)
    }
}

struct FlowLayout: Layout {

    var spacing: CGFloat = 6
    var lineSpacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(width: proposal.width ?? .infinity, subviews: subviews)
        let width = rows.map(\.width).max() ?? 0
        let height = rows.map(\.height).reduce(0, +) + CGFloat(max(rows.count - 1, 0)) * lineSpacing
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(width: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y + (row.height - size.height) / 2), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + lineSpacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var current = Row()
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let needed = current.indices.isEmpty ? size.width : current.width + spacing + size.width
            if needed > width, !current.indices.isEmpty {
                rows.append(current)
                current = Row()
            }
            current.width = current.indices.isEmpty ? size.width : current.width + spacing + size.width
            current.height = max(current.height, size.height)
            current.indices.append(index)
        }
        if !current.indices.isEmpty { rows.append(current) }
        return rows
    }
}
