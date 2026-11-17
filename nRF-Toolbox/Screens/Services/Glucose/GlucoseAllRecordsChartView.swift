

import SwiftUI
import Charts
import iOS_Common_Libraries


struct GlucoseAllRecordsChartView: View {
    
    @Environment(GlucoseViewModel.self) private var viewModel: GlucoseViewModel
    
    private let tint: Color = Color.orange
    
    var body: some View {
        VStack(spacing: 12) {
            VStack(spacing: 2) {
                Text(viewModel.allRecords.last?.measurement?.formatted() ?? "N/A")
                    .font(.system(size: 46, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .contentTransition(.numericText())
                
                Text("Latest Value")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.inkMuted)
            }
            .frame(maxWidth: .infinity)
            
            @Bindable var bindableVM = viewModel
            Chart {
                ForEach(viewModel.allRecords, id: \.sequenceNumber) { value in
                    AreaMark(
                        x: .value("Sequence Number", value.sequenceNumber),
                        yStart: .value("Minimum", viewModel.minY),
                        yEnd: .value("Glucose Measurement", value.measurement?.value ?? 0.0)
                    )
                    .foregroundStyle(LinearGradient(colors: [tint.opacity(0.42), tint.opacity(0.02)], startPoint: .top, endPoint: .bottom))
                    .interpolationMethod(.catmullRom)
                    
                    LineMark(
                        x: .value("Sequence Number", value.sequenceNumber),
                        y: .value("Glucose Measurement", value.measurement?.value ?? 0.0)
                    )
                    .foregroundStyle(tint.mix(with: .white, by: 0.3))
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.catmullRom)
                    
                    PointMark(
                        x: .value("Sequence Number", value.sequenceNumber),
                        y: .value("Glucose Measurement", value.measurement?.value ?? 0.0)
                    )
                    .symbol {
                        Circle()
                            .fill(.white)
                            .frame(width: 7, height: 7)
                            .overlay(Circle().stroke(tint, lineWidth: 2))
                    }
                    
                    if value.sequenceNumber == viewModel.allRecords.last?.sequenceNumber {
                        PointMark(
                            x: .value("Sequence Number", value.sequenceNumber),
                            y: .value("Glucose Measurement", value.measurement?.value ?? 0.0)
                        )
                        .symbol {
                            Circle()
                                .fill(.white)
                                .frame(width: 12, height: 12)
                                .overlay(Circle().stroke(tint, lineWidth: 3))
                                .shadow(color: tint, radius: 6)
                        }
                        .annotation(position: .top, spacing: 6, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                            Text(String(format: "%.1f", value.measurement?.value ?? 0.0))
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                        }
                    }
                }
            }
            .shadow(color: tint.opacity(0.45), radius: 6)
            .frame(height: 180)
            .chartYScale(domain: [viewModel.minY, viewModel.maxY],
                         range: .plotDimension(padding: 8))
            .chartYAxis {
                AxisMarks(position: .trailing) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color.white.opacity(0.08))
                    
                    if let value = value.as(Double.self) {
                        AxisValueLabel {
                            Text("\(String(format: "%.1f", value))")
                                .font(.caption2)
                                .foregroundStyle(Color.inkMuted)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .font(.caption2)
                        .foregroundStyle(Color.inkMuted)
                }
            }
            .chartScrollableAxes(.horizontal)
            .chartXScale(domain: [-1, viewModel.maxX+5])
            .chartXVisibleDomain(length: 10)
            .chartScrollPosition(x: $bindableVM.scrollPosition)
            
            HStack {
                SilkscreenLabel(text: "Glucose · 0x2A18")
                Spacer()
                SilkscreenLabel(text: "\(viewModel.allRecords.count) records", tint: tint.mix(with: .white, by: 0.3))
            }
        }
        .padding(.vertical, 6)
        
        NavigationLink {
            GlucoseListView(viewModel.allRecords)
                .environment(viewModel)
        } label: {
            TileLabel(title: "View All Records", systemImage: "list.bullet", tint: tint)
        }
    }
}
