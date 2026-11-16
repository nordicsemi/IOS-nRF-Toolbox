import SwiftUI
import iOS_Common_Libraries
import iOS_Bluetooth_Numbers_Database

struct ServiceAppearance: Equatable {

    let symbol: String
    let color: Color
    var asset: String?

    static let generic = ServiceAppearance(symbol: "cpu", color: .nordicLake)
    static let multi = ServiceAppearance(symbol: "square.stack.3d.up.fill", color: .nordicBlueslate)

    var image: Image {
        if let asset {
            return Image(asset).renderingMode(.template)
        }
        return Image(systemName: symbol)
    }

    var palette: [Color] {
        [color, color.mix(with: .nordicBlueslate, by: 0.45), color.mix(with: .white, by: 0.25)]
    }

    init(symbol: String, color: Color, asset: String? = nil) {
        self.symbol = symbol
        self.color = color
        self.asset = asset
    }

    init(_ viewModel: any SupportedServiceViewModel) {
        switch viewModel {
        case is HeartRateViewModel:
            self.init(symbol: "heart.fill", color: .red)
        case is BatteryViewModel:
            self.init(symbol: "battery.75percent", color: .green)
        case is BloodPressureViewModel:
            self.init(symbol: "drop.fill", color: .purple)
        case is CuffPressureViewModel:
            self.init(symbol: "gauge.with.dots.needle.67percent", color: .pink)
        case is GlucoseViewModel:
            self.init(symbol: "syringe.fill", color: .orange)
        case is CGMSViewModel:
            self.init(symbol: "waveform.path", color: .yellow)
        case is HealthThermometerViewModel:
            self.init(symbol: "medical.thermometer.fill", color: .indigo)
        case is CyclingServiceViewModel:
            self.init(symbol: "figure.outdoor.cycle", color: .green)
        case is RunningServiceViewModel:
            self.init(symbol: "figure.run", color: .cyan)
        case is BlinkyViewModel:
            self.init(symbol: "lightbulb.max.fill", color: .nordicSun)
        case is QuickStartViewModel:
            self.init(symbol: "bolt.fill", color: .nordicPower, asset: "QuickStart")
        case is ThroughputViewModel:
            self.init(symbol: "gauge.with.needle.fill", color: .nordicLake)
        case is UARTViewModel:
            self.init(symbol: "text.bubble.fill", color: .nordicBlue)
        case is ObservabilityViewModel:
            self.init(symbol: "waveform.path.ecg", color: .nordicBlueslate)
        default:
            self = .generic
        }
    }

    init(service: Service) {
        switch service {
        case .heartRate: self.init(symbol: "heart.fill", color: .red)
        case .runningSpeedAndCadence: self.init(symbol: "figure.run", color: .cyan)
        case .cyclingSpeedAndCadence: self.init(symbol: "figure.outdoor.cycle", color: .green)
        case .batteryService: self.init(symbol: "battery.75percent", color: .green)
        case .bloodPressure: self.init(symbol: "drop.fill", color: .purple)
        case .glucose: self.init(symbol: "syringe.fill", color: .orange)
        case .continuousGlucoseMonitoring: self.init(symbol: "waveform.path", color: .yellow)
        case .healthThermometer: self.init(symbol: "medical.thermometer.fill", color: .indigo)
        case .nordicsemiLedAndButton: self.init(symbol: "lightbulb.max.fill", color: .nordicSun)
        case .throughputService: self.init(symbol: "gauge.with.needle.fill", color: .nordicLake)
        case .nordicsemiUART: self.init(symbol: "text.bubble.fill", color: .nordicBlue)
        case .quickStartService: self.init(symbol: "bolt.fill", color: .nordicPower, asset: "QuickStart")
        case .memfaultMDS: self.init(symbol: "waveform.path.ecg", color: .nordicBlueslate)
        default: self = .generic
        }
    }

    init(services: Set<Service>) {
        let primary = services
            .filter { $0.isSupported && $0 != .batteryService && $0 != .deviceInformation }
            .sorted { $0.name < $1.name }
        switch primary.count {
        case 0: self = .generic
        case 1: self.init(service: primary[0])
        default: self = .multi
        }
    }
}

struct GlyphTile: View {

    let appearance: ServiceAppearance
    var size: CGFloat = 36

    var body: some View {
        appearance.image
            .resizable()
            .scaledToFit()
            .fontWeight(.semibold)
            .foregroundStyle(.white)
            .frame(width: size * 0.52, height: size * 0.52)
            .frame(width: size, height: size)
            .background {
                RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [appearance.color.mix(with: .white, by: 0.18), appearance.color.mix(with: .black, by: 0.12)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                            .strokeBorder(.white.opacity(0.25), lineWidth: 0.5)
                    }
            }
            .shadow(color: appearance.color.opacity(0.35), radius: size * 0.12, y: size * 0.06)
            .accessibilityHidden(true)
    }
}

struct ServiceChip: View {

    let service: Service

    var body: some View {
        let appearance = ServiceAppearance(service: service)
        HStack(spacing: 4) {
            appearance.image
                .resizable()
                .scaledToFit()
                .frame(width: 10, height: 10)
            Text(service.displayName)
                .lineLimit(1)
        }
        .font(.caption2.weight(.semibold))
        .foregroundStyle(appearance.color.mix(with: .primary, by: 0.15))
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(Capsule(style: .continuous).fill(appearance.color.opacity(0.14)))
    }
}

struct ServiceSectionHeader: View {

    let title: String
    let appearance: ServiceAppearance

    var body: some View {
        HStack(spacing: 8) {
            appearance.image
                .resizable()
                .scaledToFit()
                .frame(width: 13, height: 13)
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(appearance.color.gradient))
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
        }
        .textCase(nil)
        .padding(.bottom, 2)
    }
}
