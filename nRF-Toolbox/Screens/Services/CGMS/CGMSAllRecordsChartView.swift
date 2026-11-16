

import SwiftUI
import Charts
import iOS_Common_Libraries


struct CGMSAllRecordsChartView: View {
    
    @Environment(CGMSViewModel.self) private var viewModel: CGMSViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(viewModel.records.count) Records")
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
            
            Text(viewModel.records.last?.measurement.formatted(.measurement(width: .abbreviated, usage: .asProvided)) ?? "N/A")
                .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                .monospacedDigit()
            
            Text("Current Value")
                .font(.footnote)
                .foregroundStyle(.secondary)
            
            @Bindable var bindableVM = viewModel
            Chart {
                ForEach(viewModel.records, id: \.timeOffset) { value in
                    AreaMark(
                        x: .value("Sequence Number", value.timeOffset),
                        yStart: .value("Minimum", viewModel.minY),
                        yEnd: .value("Glucose Measurement", value.measurement.value)
                    )
                    .foregroundStyle(LinearGradient(colors: [Color.yellow.mix(with: .orange, by: 0.5).opacity(0.35), Color.yellow.mix(with: .orange, by: 0.5).opacity(0.02)], startPoint: .top, endPoint: .bottom))
                    
                    LineMark(
                        x: .value("Sequence Number", value.timeOffset),
                        y: .value("Glucose Measurement", value.measurement.value)
                    )
                    .foregroundStyle(Color.yellow.mix(with: .orange, by: 0.5))
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                    
                    PointMark(
                        x: .value("Sequence Number", value.timeOffset),
                        y: .value("Glucose Measurement", value.measurement.value)
                    )
                    .symbolSize(24)
                    .foregroundStyle(Color.yellow.mix(with: .orange, by: 0.5))
                }
                .interpolationMethod(.catmullRom)
            }
            .frame(height: 180)
            .chartYScale(domain: [viewModel.minY, viewModel.maxY],
                         range: .plotDimension(padding: 8))
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 3]))
                        .foregroundStyle(.quaternary)
                    
                    if let value = value.as(Double.self) {
                        AxisValueLabel {
                            Text("\(String(format: "%.1f", value))")
                                .font(.caption2)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .font(.caption2)
                }
            }
            .chartScrollableAxes(.horizontal)
            .chartXScale(domain: [0, max(20, Double(viewModel.records.count+5))])
            .chartXVisibleDomain(length: 10)
            .chartScrollPosition(x: $bindableVM.scrollPosition)
            .padding(.top, 8)
        }
        .padding(.vertical, 4)
        
        NavigationLink {
            CGMSRecordList()
                .environment(viewModel)
        } label: {
            TileLabel(title: "View All Records", systemImage: "list.bullet", tint: .orange)
        }
    }
}
