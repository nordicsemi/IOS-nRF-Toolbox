import SwiftUI
import iOS_Common_Libraries

struct DeviceHeroView: View {

    @Environment(DeviceDetailsViewModel.self) private var deviceViewModel: DeviceDetailsViewModel

    var body: some View {
        let appearance = ServiceAppearance(services: deviceViewModel.device.services)
        VStack(spacing: 14) {
            StatStrip(items: stripItems)

            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [appearance.color.opacity(0.45), .clear], center: .center, startRadius: 4, endRadius: 70))
                    .frame(width: 150, height: 150)
                    .blur(radius: 8)
                GlyphTile(appearance: appearance, size: 76)
                    .symbolEffect(.bounce, value: deviceViewModel.isInitialized)
            }
            .frame(height: 110)

            VStack(spacing: 4) {
                Text(deviceViewModel.device.name ?? "Unnamed Device")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)

                HStack(spacing: 6) {
                    PulseDot(tint: statusTint, isActive: isLive)
                    Text(statusLine)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color.inkMuted)
                        .contentTransition(.interpolate)
                        .lineLimit(1)
                }
            }

            if signal.count > 1 {
                SignalCurve(values: signal, tint: appearance.color.mix(with: .nordicGlow, by: 0.5))
                    .frame(height: 120)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .animation(.smooth, value: statusLine)
        .accessibilityElement(children: .combine)
    }

    private var stripItems: [StatStrip.Item] {
        var items: [StatStrip.Item] = []
        if let rssi = signal.last {
            items.append(.init(symbol: "wifi", value: "\(Int(rssi))", unit: "dBm", tint: .nordicGlow))
        }
        if let level = deviceViewModel.batteryServiceViewModel?.currentBatteryLevel {
            items.append(.init(symbol: batterySymbol(level), value: "\(level)", unit: "%", tint: level < 20 ? .red : .green))
        }
        let count = deviceViewModel.supportedServiceViewModels.count
        items.append(.init(symbol: "square.stack.3d.up.fill", value: "\(count)", unit: count == 1 ? "service" : "services", tint: .nordicSand))
        if let fw = deviceViewModel.deviceInfo?.firmwareRevision?.trimmingCharacters(in: .whitespacesAndNewlines), !fw.isEmpty {
            items.append(.init(symbol: "cpu", value: fw, unit: nil, tint: .nordicGlow))
        }
        return items
    }

    private func batterySymbol(_ level: UInt) -> String {
        switch level {
        case 0..<13: "battery.0percent"
        case 13..<38: "battery.25percent"
        case 38..<63: "battery.50percent"
        case 63..<88: "battery.75percent"
        default: "battery.100percent"
        }
    }

    private var signal: [Double] {
        guard isLive, let data = deviceViewModel.signalViewModel?.environment.chartData else { return [] }
        return data.suffix(30).map { Double($0.signal) }
    }

    private var statusLine: String {
        let info = deviceViewModel.deviceInfo
        let detail = [info?.manufacturerName, info?.modelNumber]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        let status = statusText
        return detail.isEmpty ? status : "\(status) · \(detail)"
    }

    private var isLive: Bool {
        if case .connected = deviceViewModel.device.status { return true }
        return false
    }

    private var statusText: String {
        switch deviceViewModel.device.status {
        case .connected where !deviceViewModel.isInitialized: "Discovering services"
        case .connected: "Connected"
        case .connecting: "Connecting"
        case .userInitiatedDisconnection: "Disconnecting"
        case .error: "Disconnected"
        }
    }

    private var statusTint: Color {
        switch deviceViewModel.device.status {
        case .connected where deviceViewModel.isInitialized: .green
        case .error: .red
        default: .yellow
        }
    }
}

struct StatStrip: View {

    struct Item: Identifiable {
        let symbol: String
        let value: String
        let unit: String?
        let tint: Color
        var id: String { symbol + (unit ?? "") }
    }

    let items: [Item]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                if index > 0 {
                    Rectangle()
                        .fill(Color.glassStroke)
                        .frame(width: 0.75, height: 18)
                }
                HStack(spacing: 5) {
                    Image(systemName: item.symbol)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(item.tint)
                    Text(item.value)
                        .font(.headline.weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .fixedSize()
                    if let unit = item.unit {
                        Text(unit)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.inkMuted)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            }
        }
        .padding(.horizontal, 6)
        .background {
            Capsule(style: .continuous)
                .fill(Color.glassFill)
                .overlay(Capsule(style: .continuous).strokeBorder(Color.glassStroke, lineWidth: 0.75))
        }
        .animation(.snappy, value: items.map(\.value))
    }
}

struct SignalCurve: View {

    let values: [Double]
    var tint: Color = .nordicGlow

    private var range: ClosedRange<Double> {
        let lo = (values.min() ?? -100) - 4
        let hi = (values.max() ?? -40) + 4
        return lo...max(hi, lo + 8)
    }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { proxy in
                let rect = CGRect(origin: .zero, size: proxy.size).insetBy(dx: 0, dy: 8)
                let points = GlowCurve.points(values, range: range, in: rect)
                ZStack(alignment: .topLeading) {
                    GlowCurveView(values: values, range: range, tint: tint)
                    if let peakIndex = values.indices.max(by: { values[$0] < values[$1] }), points.indices.contains(peakIndex), peakIndex < values.count - 3 {
                        VStack(spacing: 0) {
                            Text("\(Int(values[peakIndex]))")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                            Text("peak")
                                .font(.caption2)
                                .foregroundStyle(Color.inkMuted)
                        }
                        .position(x: points[peakIndex].x, y: max(points[peakIndex].y - 22, 10))
                    }
                }
            }

            HStack {
                SilkscreenLabel(text: "RSSI · last \(values.count) s")
                Spacer()
                if let last = values.last {
                    SilkscreenLabel(text: "\(Int(last)) dBm", tint: tint)
                }
            }
        }
    }
}
