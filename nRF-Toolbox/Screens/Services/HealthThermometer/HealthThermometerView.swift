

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
        VStack(spacing: 4) {
            Image(systemName: "thermometer.variable")
                .font(.title)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color.nordicFall)
            
            if let temperature = viewModel.measurement?.temperature {
                Text(Self.measurementFormatter.string(from: temperature))
                    .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                    .monospacedDigit()
                    .contentTransition(.numericText())
            } else {
                Text("N/A")
                    .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            
            Text("Measurement")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        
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
