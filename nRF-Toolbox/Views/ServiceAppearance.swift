import SwiftUI
import iOS_Common_Libraries
import iOS_Bluetooth_Numbers_Database

struct ServiceAppearance: Equatable {

    let symbol: String
    let color: Color
    var asset: String?
    var code: String?

    static let generic = ServiceAppearance(symbol: "cpu", color: .nordicLake)
    static let multi = ServiceAppearance(symbol: "square.stack.3d.up.fill", color: .nordicBlueslate.mix(with: .nordicBlue, by: 0.55))

    var image: Image {
        if let asset {
            return Image(asset).renderingMode(.template)
        }
        return Image(systemName: symbol)
    }

    var palette: [Color] {
        [color, color.mix(with: .nordicBlueslate, by: 0.45), color.mix(with: .white, by: 0.25)]
    }

    init(symbol: String, color: Color, asset: String? = nil, code: String? = nil) {
        self.symbol = symbol
        self.color = color
        self.asset = asset
        self.code = code
    }

    init(_ viewModel: any SupportedServiceViewModel) {
        switch viewModel {
        case is HeartRateViewModel:
            self.init(symbol: "heart.fill", color: .red, code: "0x180D")
        case is BatteryViewModel:
            self.init(symbol: "battery.75percent", color: .green, code: "0x180F")
        case is BloodPressureViewModel:
            self.init(symbol: "drop.fill", color: .purple, code: "0x1810")
        case is CuffPressureViewModel:
            self.init(symbol: "gauge.with.dots.needle.67percent", color: .pink, code: "0x2A36")
        case is GlucoseViewModel:
            self.init(symbol: "syringe.fill", color: .orange, code: "0x1808")
        case is CGMSViewModel:
            self.init(symbol: "waveform.path", color: .yellow, code: "0x181F")
        case is HealthThermometerViewModel:
            self.init(symbol: "medical.thermometer.fill", color: .indigo, code: "0x1809")
        case is CyclingServiceViewModel:
            self.init(symbol: "figure.outdoor.cycle", color: .green, code: "0x1816")
        case is RunningServiceViewModel:
            self.init(symbol: "figure.run", color: .cyan, code: "0x1814")
        case is BlinkyViewModel:
            self.init(symbol: "lightbulb.max.fill", color: .nordicSun, code: "LBS")
        case is QuickStartViewModel:
            self.init(symbol: "bolt.fill", color: .nordicPower, asset: "QuickStart", code: "QSS")
        case is ThroughputViewModel:
            self.init(symbol: "gauge.with.needle.fill", color: .nordicLake, code: "TPS")
        case is UARTViewModel:
            self.init(symbol: "text.bubble.fill", color: .nordicBlue, code: "NUS")
        case is ObservabilityViewModel:
            self.init(symbol: "waveform.path.ecg", color: .nordicBlueslate.mix(with: .nordicBlue, by: 0.5), code: "MDS")
        case is DFUViewModel:
            self.init(symbol: "arrow.triangle.2.circlepath", color: .nordicBlue, code: "DFU")
        default:
            self = .generic
        }
    }

    init(service: Service) {
        switch service {
        case .heartRate: self.init(symbol: "heart.fill", color: .red, code: "0x180D")
        case .runningSpeedAndCadence: self.init(symbol: "figure.run", color: .cyan, code: "0x1814")
        case .cyclingSpeedAndCadence: self.init(symbol: "figure.outdoor.cycle", color: .green, code: "0x1816")
        case .batteryService: self.init(symbol: "battery.75percent", color: .green, code: "0x180F")
        case .bloodPressure: self.init(symbol: "drop.fill", color: .purple, code: "0x1810")
        case .glucose: self.init(symbol: "syringe.fill", color: .orange, code: "0x1808")
        case .continuousGlucoseMonitoring: self.init(symbol: "waveform.path", color: .yellow, code: "0x181F")
        case .healthThermometer: self.init(symbol: "medical.thermometer.fill", color: .indigo, code: "0x1809")
        case .nordicsemiLedAndButton: self.init(symbol: "lightbulb.max.fill", color: .nordicSun, code: "LBS")
        case .throughputService: self.init(symbol: "gauge.with.needle.fill", color: .nordicLake, code: "TPS")
        case .nordicsemiUART: self.init(symbol: "text.bubble.fill", color: .nordicBlue, code: "NUS")
        case .quickStartService: self.init(symbol: "bolt.fill", color: .nordicPower, asset: "QuickStart", code: "QSS")
        case .memfaultMDS: self.init(symbol: "waveform.path.ecg", color: .nordicBlueslate.mix(with: .nordicBlue, by: 0.5), code: "MDS")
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
        ChipGlyph(image: appearance.image, tint: appearance.color, size: size, scale: 0.5)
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
        .foregroundStyle(appearance.color.mix(with: .white, by: 0.35))
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background {
            Capsule(style: .continuous)
                .fill(appearance.color.opacity(0.16))
                .overlay(Capsule(style: .continuous).strokeBorder(appearance.color.opacity(0.3), lineWidth: 0.5))
        }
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
                .frame(width: 14, height: 14)
                .foregroundStyle(appearance.color.mix(with: .white, by: 0.3))
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            Spacer(minLength: 8)
            if let code = appearance.code {
                SilkscreenLabel(text: code)
            }
        }
        .textCase(nil)
        .padding(.bottom, 2)
    }
}
