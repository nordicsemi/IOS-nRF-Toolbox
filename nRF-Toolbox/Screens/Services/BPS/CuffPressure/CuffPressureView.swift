

import SwiftUI
import iOS_Common_Libraries


struct CuffPressureView: View {
    
    @Environment(CuffPressureViewModel.self) private var viewModel: CuffPressureViewModel
    
    var body: some View {
        if let currentValue = viewModel.currentValue {
            CuffPressureGrid(currentValue)
        } else {
            OceanEmptyState(symbol: "gauge.with.dots.needle.67percent", tint: .pink, title: "No Data", message: "No Intermediate Cuff Pressure Data Available.", code: "Cuff Pressure · 0x2A36")
        }
    }
}


struct CuffPressureGrid: View {
    
    private static let timestampFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a, dd/MM/yyyy"
        return formatter
    }()
    
    private let measurement: CuffPressureMeasurement
    
    init(_ measurement: CuffPressureMeasurement) {
        self.measurement = measurement
    }
    
    var body: some View {
        NumberedColumnGrid(columns: 2, data: attributes) { item in
            StatTile(title: item.title, value: item.value, unit: item.unit,
                     systemImage: item.title == "Heart Rate" ? "heart.fill" : "gauge.with.dots.needle.67percent",
                     tint: item.title == "Heart Rate" ? .red : .pink)
        }
        .padding(.vertical, 6)
        
        if let date = measurement.timestamp {
            LabeledContent {
                Text(Self.timestampFormatter.string(from: date))
            } label: {
                TileLabel(title: "Timestamp", systemImage: "stopwatch", tint: .nordicMiddleGrey)
            }
        }
    }
    
    private var attributes: [RunningAttribute] {
        var items = [RunningAttribute]()
        
        let currentKey = "Current"
        items.append(RunningAttribute(title: currentKey, value: String(format: "%.1f", measurement.cuffPressure.value), unit: measurement.cuffPressure.unit.symbol))

        let heartRateKey = "Heart Rate"
        if let heartRate = measurement.pulseRate {
            items.append(RunningAttribute(title: heartRateKey, value: "\(heartRate)", unit: "BPM"))
        } else {
            items.append(RunningAttribute(title: heartRateKey, value: "N/A", unit: "BPM"))
        }
        
        return items
    }
}

private struct OceanEmptyState: View {
    
    let symbol: String
    let tint: Color
    let title: LocalizedStringKey
    let message: LocalizedStringKey?
    var code: String?
    
    var body: some View {
        VStack(spacing: 10) {
            IconTile(systemName: symbol, tint: tint, size: 52)
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
            if let message {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(Color.inkMuted)
                    .multilineTextAlignment(.center)
            }
            if let code {
                SilkscreenLabel(text: code)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }
}
