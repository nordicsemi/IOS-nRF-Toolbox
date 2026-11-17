

import SwiftUI
import Charts


struct BatteryChart: View {
    
    let data: [ChartTimeData<Battery.Level>]
    let currentLevel: UInt?
    
    private var tint: Color {
        currentLevel.map { batteryStyle(level: $0) } ?? .nordicGlow
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 14) {
                IconTile(systemName: symbolName, tint: tint, size: 40)
                
                VStack(alignment: .leading, spacing: 0) {
                    if let currentLevel {
                        HStack(alignment: .firstTextBaseline, spacing: 3) {
                            Text("\(currentLevel)")
                                .font(.system(size: 40, weight: .bold))
                                .monospacedDigit()
                                .foregroundStyle(.white)
                                .contentTransition(.numericText(value: Double(currentLevel)))
                            Text("%")
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(Color.inkMuted)
                        }
                    } else {
                        Text("N/A")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundStyle(Color.inkMuted)
                    }
                    SilkscreenLabel(text: "Battery Level · 0x2A19")
                }
                
                Spacer()
            }
            
            chartView
                .frame(height: 120)
        }
        .padding(.vertical, 6)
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
        Chart {
            ForEach(data, id: \.date) { item in
                AreaMark(
                    x: .value("Date", item.date),
                    yStart: .value("Minimum", 0),
                    yEnd: .value("Battery Level", item.value.level)
                )
                .foregroundStyle(LinearGradient(colors: [tint.opacity(0.4), tint.opacity(0.02)], startPoint: .top, endPoint: .bottom))
                .interpolationMethod(.catmullRom)
                
                LineMark(
                    x: .value("Date", item.date),
                    y: .value("Battery Level", item.value.level)
                )
                .foregroundStyle(tint.mix(with: .white, by: 0.25))
                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .interpolationMethod(.catmullRom)

                if item.date == data.last?.date {
                    PointMark(
                        x: .value("Date", item.date),
                        y: .value("Battery Level", item.value.level)
                    )
                    .symbol {
                        Circle()
                            .fill(.white)
                            .frame(width: 10, height: 10)
                            .overlay(Circle().stroke(tint, lineWidth: 3))
                            .shadow(color: tint, radius: 6)
                    }
                }
            }
        }
        .shadow(color: tint.opacity(0.45), radius: 6)
        .chartYScale(domain: 0...100)
        .chartYAxis {
            AxisMarks(position: .trailing, values: [0, 50, 100]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                    .foregroundStyle(Color.white.opacity(0.08))
                AxisValueLabel {
                    if let level = value.as(Int.self) {
                        Text("\(level)%")
                            .font(.caption2)
                            .foregroundStyle(Color.inkMuted)
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .minute)) { _ in
                AxisValueLabel(format: .dateTime.hour().minute())
                    .font(.caption2)
                    .foregroundStyle(Color.inkMuted)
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
