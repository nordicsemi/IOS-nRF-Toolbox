

import SwiftUI
import Charts
import iOS_Common_Libraries


struct GlucoseAllRecordsChartView: View {
    
    @Environment(GlucoseViewModel.self) private var viewModel: GlucoseViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(viewModel.allRecords.count) Records")
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
            
            Text(viewModel.allRecords.last?.measurement?.formatted() ?? "N/A")
                .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                .monospacedDigit()
            
            Text("Latest Value")
                .font(.footnote)
                .foregroundStyle(.secondary)
            
            @Bindable var bindableVM = viewModel
            Chart {
                ForEach(viewModel.allRecords, id: \.sequenceNumber) { value in
                    AreaMark(
                        x: .value("Sequence Number", value.sequenceNumber),
                        yStart: .value("Minimum", viewModel.minY),
                        yEnd: .value("Glucose Measurement", value.measurement?.value ?? 0.0)
                    )
                    .foregroundStyle(LinearGradient(colors: [Color.orange.opacity(0.35), Color.orange.opacity(0.02)], startPoint: .top, endPoint: .bottom))
                    
                    LineMark(
                        x: .value("Sequence Number", value.sequenceNumber),
                        y: .value("Glucose Measurement", value.measurement?.value ?? 0.0)
                    )
                    .foregroundStyle(Color.orange)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                    
                    PointMark(
                        x: .value("Sequence Number", value.sequenceNumber),
                        y: .value("Glucose Measurement", value.measurement?.value ?? 0.0)
                    )
                    .symbolSize(24)
                    .foregroundStyle(Color.orange)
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
            .chartXScale(domain: [-1, viewModel.maxX+5])
            .chartXVisibleDomain(length: 10)
            .chartScrollPosition(x: $bindableVM.scrollPosition)
            .padding(.top, 8)
        }
        .padding(.vertical, 4)
        
        NavigationLink {
            GlucoseListView(viewModel.allRecords)
                .environment(viewModel)
        } label: {
            TileLabel(title: "View All Records", systemImage: "list.bullet", tint: .orange)
        }
    }
}
