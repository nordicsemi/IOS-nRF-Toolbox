

import SwiftUI
import iOS_Common_Libraries


struct CuffPressureView: View {
    
    @Environment(CuffPressureViewModel.self) private var viewModel: CuffPressureViewModel
    
    var body: some View {
        if let currentValue = viewModel.currentValue {
            CuffPressureGrid(currentValue)
        } else {
            NoContentView(title: "No Data", systemImage: "drop.fill", description: "No Intermediate Cuff Pressure Data Available.")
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
                     tint: item.title == "Heart Rate" ? .nordicRed : .accentColor)
        }
        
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
