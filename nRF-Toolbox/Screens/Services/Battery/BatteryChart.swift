

import SwiftUI
import Charts


struct BatteryChart: View {
    
    let data: [ChartTimeData<Battery.Level>]
    let currentLevel: UInt?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Image(systemName: symbolName)
                    .font(.title2)
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(currentLevel.map { batteryStyle(level: $0) } ?? Color.secondary)
                
                if let currentLevel {
                    Text("\(currentLevel)")
                        .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                        .monospacedDigit()
                    + Text(" %")
                        .font(.headline)
                        .foregroundColor(.secondary)
                } else {
                    Text("N/A")
                        .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
            
            chartView
                .frame(height: 120)
        }
        .padding(.vertical, 4)
    }
    
    private var symbolName: String {
        guard let currentLevel else { return "battery.0percent" }
        switch currentLevel {
        case 0..<13: return "battery.0percent"
        case 13..<38: return "battery.25percent"
        case 38..<63: return "battery.50percent"
        case 63..<88: return "battery.75percent"
        default: return "battery.100percent"
        }
    }
    
    @ViewBuilder
    var chartView: some View {
        Chart(data, id: \.date) {
            BarMark(
                x: .value("Date", $0.date),
                y: .value("Battery Level", $0.value.level),
                width: .automatic,
                height: .automatic,
                stacking: .standard
            )
            .cornerRadius(3)
            .foregroundStyle(batteryStyle(level: $0.value.level).gradient)
        }
        .chartYScale(domain: 0...100)
        .chartYAxis {
            AxisMarks(values: [0, 50, 100]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 3]))
                    .foregroundStyle(.quaternary)
                AxisValueLabel {
                    if let level = value.as(Int.self) {
                        Text("\(level)%")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .minute)) { _ in
                AxisValueLabel(format: .dateTime.hour().minute())
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    private func batteryStyle(level: UInt) -> Color {
        switch level {
        case 0..<10: .red
        case 10..<20: .orange
        default: .green
        }
    }
}
