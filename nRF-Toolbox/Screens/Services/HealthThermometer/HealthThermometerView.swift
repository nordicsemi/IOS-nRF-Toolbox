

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
        } label: {
            TileLabel(title: "Location", systemImage: "figure.dance", tint: .nordicLake)
        }
        
        LabeledContent {
            if let timestamp = viewModel.measurement?.timestamp {
                Text(Self.dateFormatter.string(from: timestamp))
            } else {
                Text("N/A")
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
        guard let celsius else { return .secondary }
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
        HStack(spacing: 20) {
            TemperatureArc(fraction: ((min(max(celsius ?? 34, 34), 42)) - 34) / 8, tint: tint, isActive: celsius != nil)
                .frame(width: 84, height: 84)
            
            VStack(alignment: .leading, spacing: 4) {
                if let temperature {
                    Text(HealthThermometerView.measurementFormatter.string(from: temperature))
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText(value: celsius ?? 0))
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                } else {
                    Text("N/A")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                
                StatusPill(text: LocalizedStringKey(status), systemImage: "circle.fill", tint: tint)
            }
            
            Spacer(minLength: 0)
        }
        .padding(.vertical, 12)
        .animation(.smooth, value: celsius)
    }
}

private struct TemperatureArc: View {
    
    let fraction: Double
    let tint: Color
    let isActive: Bool
    
    private let sweep = 0.75
    
    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: sweep)
                .stroke(Color(uiColor: .tertiarySystemFill), style: StrokeStyle(lineWidth: 9, lineCap: .round))
            Circle()
                .trim(from: 0, to: sweep)
                .stroke(
                    AngularGradient(colors: [.cyan, .green, .yellow, .orange, .red], center: .center, startAngle: .degrees(0), endAngle: .degrees(270)),
                    style: StrokeStyle(lineWidth: 9, lineCap: .round)
                )
                .opacity(isActive ? 1 : 0.25)
            Circle()
                .fill(.white)
                .frame(width: 13, height: 13)
                .overlay(Circle().fill(tint).padding(3))
                .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
                .offset(x: 42)
                .frame(width: 84, height: 84)
                .rotationEffect(.degrees(360 * sweep * fraction))
                .opacity(isActive ? 1 : 0)
        }
        .rotationEffect(.degrees(135))
        .overlay {
            Image(systemName: "medical.thermometer.fill")
                .font(.system(size: 26))
                .foregroundStyle(tint)
                .symbolRenderingMode(.hierarchical)
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.75), value: fraction)
        .accessibilityHidden(true)
    }
}
