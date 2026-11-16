

import SwiftUI


struct HealthThermometerView: View {
    
    @Environment(HealthThermometerViewModel.self) private var viewModel: HealthThermometerViewModel
    
    static let measurementFormatter = MeasurementFormatter()
    
    static let dateFormatter: DateFormatter = {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US")
        dateFormatter.setLocalizedDateFormatFromTemplate("E d MMM yyyy HH:mm:ss")
        return dateFormatter
    }()
    
    var body: some View {
        ThermometerHero(temperature: viewModel.measurement?.temperature)
        
        LabeledContent {
            Text(viewModel.measurement?.location?.description ?? "N/A")
                .foregroundStyle(Color.inkMuted)
        } label: {
            TileLabel(title: "Location", systemImage: "figure.dance", tint: .nordicGlow)
        }
        
        LabeledContent {
            if let timestamp = viewModel.measurement?.timestamp {
                Text(Self.dateFormatter.string(from: timestamp))
                    .foregroundStyle(Color.inkMuted)
            } else {
                Text("N/A")
                    .foregroundStyle(Color.inkMuted)
            }
        } label: {
            TileLabel(title: "Timestamp", systemImage: "stopwatch", tint: .nordicMiddleGrey)
        }
    }
}


private struct ThermometerHero: View {
    
    let temperature: Measurement<UnitTemperature>?
    
    private var celsius: Double? {
        temperature?.converted(to: .celsius).value
    }
    
    private var tint: Color {
        guard let celsius else { return .nordicGlow }
        switch celsius {
        case ..<36: return .cyan
        case ..<37.5: return .green
        case ..<38.5: return .orange
        default: return .red
        }
    }
    
    private var status: String {
        guard let celsius else { return "Waiting for measurement" }
        switch celsius {
        case ..<36: return "Below normal"
        case ..<37.5: return "Normal"
        case ..<38.5: return "Elevated"
        default: return "High"
        }
    }
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                TemperatureArc(fraction: ((min(max(celsius ?? 34, 34), 42)) - 34) / 8, tint: tint, isActive: celsius != nil)
                    .frame(width: 210, height: 210)
                
                VStack(spacing: 4) {
                    Image(systemName: "medical.thermometer.fill")
                        .font(.title3)
                        .foregroundStyle(tint)
                    
                    if let temperature {
                        Text(HealthThermometerView.measurementFormatter.string(from: temperature))
                            .font(.system(size: 42, weight: .bold))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                            .contentTransition(.numericText(value: celsius ?? 0))
                            .minimumScaleFactor(0.6)
                            .lineLimit(1)
                    } else {
                        Text("N/A")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundStyle(Color.inkMuted)
                    }
                    
                    StatusPill(text: LocalizedStringKey(status), systemImage: "circle.fill", tint: tint)
                }
                .frame(width: 150)
            }
            .overlay(alignment: .bottom) {
                HStack {
                    SilkscreenLabel(text: "34°")
                    Spacer()
                    SilkscreenLabel(text: "42°")
                }
                .frame(width: 170)
            }
            
            SilkscreenLabel(text: "Temperature Measurement · 0x2A1C")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .animation(.smooth, value: celsius)
    }
}

private struct TemperatureArc: View {
    
    let fraction: Double
    let tint: Color
    let isActive: Bool
    
    private let sweep = 0.75
    
    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                Circle()
                    .trim(from: 0, to: sweep)
                    .stroke(Color.white.opacity(0.08), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                Circle()
                    .trim(from: 0, to: sweep)
                    .stroke(Color.glassStroke, style: StrokeStyle(lineWidth: 1, dash: [1, 7]))
                    .padding(-14)
                Circle()
                    .trim(from: 0, to: sweep * max(fraction, 0.001))
                    .stroke(
                        AngularGradient(colors: [.cyan, .green, .yellow, .orange, .red], center: .center, startAngle: .degrees(0), endAngle: .degrees(270)),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .shadow(color: tint.opacity(0.7), radius: 8)
                    .opacity(isActive ? 1 : 0)
                Circle()
                    .fill(.white)
                    .frame(width: 18, height: 18)
                    .overlay(Circle().stroke(tint, lineWidth: 4))
                    .shadow(color: tint, radius: 6)
                    .offset(x: side / 2)
                    .frame(width: side, height: side)
                    .rotationEffect(.degrees(360 * sweep * fraction))
                    .opacity(isActive ? 1 : 0)
            }
            .frame(width: side, height: side)
            .rotationEffect(.degrees(135))
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.75), value: fraction)
        .accessibilityHidden(true)
    }
}
