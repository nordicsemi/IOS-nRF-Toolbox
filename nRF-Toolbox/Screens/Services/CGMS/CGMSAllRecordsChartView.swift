

import SwiftUI
import Charts
import iOS_Common_Libraries


struct CGMSAllRecordsChartView: View {
    
    @Environment(CGMSViewModel.self) private var viewModel: CGMSViewModel
    
    private let tint: Color = Color.yellow.mix(with: .orange, by: 0.5)
    
    var body: some View {
        VStack(spacing: 12) {
            VStack(spacing: 2) {
                Text(viewModel.records.last?.measurement.formatted(.measurement(width: .abbreviated, usage: .asProvided)) ?? "N/A")
                    .font(.system(size: 46, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .contentTransition(.numericText())
                
                Text("Current Value")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.inkMuted)
            }
            .frame(maxWidth: .infinity)
            
            @Bindable var bindableVM = viewModel
            Chart {
                ForEach(viewModel.records, id: \.timeOffset) { value in
                    AreaMark(
                        x: .value("Sequence Number", value.timeOffset),
                        yStart: .value("Minimum", viewModel.minY),
                        yEnd: .value("Glucose Measurement", value.measurement.value)
                    )
                    .foregroundStyle(LinearGradient(colors: [tint.opacity(0.42), tint.opacity(0.02)], startPoint: .top, endPoint: .bottom))
                    .interpolationMethod(.catmullRom)
                    
                    LineMark(
                        x: .value("Sequence Number", value.timeOffset),
                        y: .value("Glucose Measurement", value.measurement.value)
                    )
                    .foregroundStyle(tint.mix(with: .white, by: 0.3))
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.catmullRom)
                    
                    PointMark(
                        x: .value("Sequence Number", value.timeOffset),
                        y: .value("Glucose Measurement", value.measurement.value)
                    )
                    .symbol {
                        Circle()
                            .fill(.white)
                            .frame(width: 7, height: 7)
                            .overlay(Circle().stroke(tint, lineWidth: 2))
                    }
                    
                    if value.timeOffset == viewModel.records.last?.timeOffset {
                        PointMark(
                            x: .value("Sequence Number", value.timeOffset),
                            y: .value("Glucose Measurement", value.measurement.value)
                        )
                        .symbol {
                            Circle()
                                .fill(.white)
                                .frame(width: 12, height: 12)
                                .overlay(Circle().stroke(tint, lineWidth: 3))
                                .shadow(color: tint, radius: 6)
                        }
                        .annotation(position: .top, spacing: 6, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                            Text(String(format: "%.1f", value.measurement.value))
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
            .chartXScale(domain: [0, max(20, Double(viewModel.records.count+5))])
            .chartXVisibleDomain(length: 10)
            .chartScrollPosition(x: $bindableVM.scrollPosition)
            
            HStack {
                SilkscreenLabel(text: "CGM Measurement · 0x2AA7")
                Spacer()
                SilkscreenLabel(text: "\(viewModel.records.count) records", tint: tint.mix(with: .white, by: 0.3))
            }
        }
        .padding(.vertical, 6)
        
        NavigationLink {
            CGMSRecordList()
                .environment(viewModel)
        } label: {
            TileLabel(title: "View All Records", systemImage: "list.bullet", tint: tint)
        }
    }
}
