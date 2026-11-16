import SwiftUI
import iOS_Common_Libraries

struct DeviceHeroView: View {

    @Environment(DeviceDetailsViewModel.self) private var deviceViewModel: DeviceDetailsViewModel

    var body: some View {
        let appearance = ServiceAppearance(services: deviceViewModel.device.services)
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                appearance.image
                    .resizable()
                    .scaledToFit()
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(width: 30, height: 30)
                    .frame(width: 60, height: 60)
                    .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous).strokeBorder(.white.opacity(0.35), lineWidth: 0.75))
                    .symbolEffect(.bounce, value: deviceViewModel.isInitialized)

                Spacer()

                if let level = deviceViewModel.batteryServiceViewModel?.currentBatteryLevel {
                    BatteryRing(level: level)
                }
            }

            Spacer(minLength: 18)

            Text(deviceViewModel.device.name ?? "Unnamed Device")
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.7)

            if let subtitle {
                Text(subtitle)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .lineLimit(1)
                    .padding(.top, 2)
            }

            HStack(spacing: 8) {
                GlassCapsule {
                    HStack(spacing: 6) {
                        PulseDot(tint: statusTint, isActive: isLive)
                        Text(statusText)
                            .contentTransition(.interpolate)
                    }
                }

                if let rssi {
                    GlassCapsule {
                        HStack(spacing: 5) {
                            Image(systemName: "wifi", variableValue: signalValue(rssi))
                            Text("\(rssi) dBm")
                                .monospacedDigit()
                                .contentTransition(.numericText(value: Double(rssi)))
                        }
                    }
                }

                Spacer(minLength: 0)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .environment(\.colorScheme, .dark)
            .padding(.top, 14)
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 220, alignment: .topLeading)
        .background {
            ZStack {
                LivingGradient(colors: appearance.palette)
                LinearGradient(colors: [.clear, .black.opacity(0.28)], startPoint: .top, endPoint: .bottom)
                Image(systemName: appearance.symbol)
                    .font(.system(size: 190, weight: .bold))
                    .foregroundStyle(.white.opacity(0.08))
                    .rotationEffect(.degrees(-12))
                    .offset(x: 110, y: 40)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: appearance.color.opacity(0.35), radius: 18, y: 10)
        .animation(.smooth, value: statusText)
        .accessibilityElement(children: .combine)
    }

    private var subtitle: String? {
        let info = deviceViewModel.deviceInfo
        let parts = [info?.manufacturerName, info?.modelNumber].compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        if !parts.isEmpty { return parts.joined(separator: " · ") }
        let names = deviceViewModel.supportedServiceViewModels.map(\.description)
        guard !names.isEmpty else { return nil }
        let joined = names.joined(separator: " · ")
        let deviceName = deviceViewModel.device.name?.lowercased() ?? ""
        return joined.lowercased() == deviceName ? nil : joined
    }

    private var rssi: Int? {
        guard isLive else { return nil }
        return deviceViewModel.signalViewModel?.environment.chartData.last?.signal
    }

    private func signalValue(_ rssi: Int) -> Double {
        min(max(Double(rssi + 100) / 50, 0.05), 1)
    }

    private var isLive: Bool {
        if case .connected = deviceViewModel.device.status { return true }
        return false
    }

    private var statusText: String {
        switch deviceViewModel.device.status {
        case .connected where !deviceViewModel.isInitialized: "Discovering"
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

struct BatteryRing: View {

    let level: UInt

    private var tint: Color {
        switch level {
        case 0..<15: .red
        case 15..<35: .yellow
        default: .green
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.22), lineWidth: 5)
            Circle()
                .trim(from: 0, to: CGFloat(min(level, 100)) / 100)
                .stroke(tint.mix(with: .white, by: 0.25), style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.smooth, value: level)
            VStack(spacing: -1) {
                Text("\(level)")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(level)))
                Image(systemName: "bolt.fill")
                    .font(.system(size: 8, weight: .bold))
                    .opacity(0.8)
            }
            .foregroundStyle(.white)
        }
        .frame(width: 50, height: 50)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Battery \(level) percent")
    }
}
