//
//  SignalChartView.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 19/10/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import Charts

private typealias Env = SignalChartViewModel.Environment

// MARK: - ChartData

private extension Env.ChartData {
    var pointMark: PointMark {
        PointMark(
            x: .value("Time", date),
            y: .value("Signal", signal)
        )
    }
    
    var style: Color {
        switch signal {
        case 5...: return Color.gray
        case (-60)...: return Color.green
        case (-75)...: return Color.yellow
        case (-90)...: return Color.orange
        default: return Color.red
        }
    }
}

// MARK: - SignalChart

struct SignalChart: View {
    @Environment(Env.self) private var environment: Env
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                IconTile(systemName: "wifi", tint: .nordicGlow, size: 34)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("RSSI")
                        .font(.headline)
                        .foregroundStyle(.white)
                    
                    Text("Updated once per second")
                        .foregroundStyle(Color.inkMuted)
                        .font(.caption)
                }
                
                Spacer()
                
                if let last = environment.chartData.last {
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text("\(last.signal)")
                            .font(.system(size: 28, weight: .bold))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                            .contentTransition(.numericText(value: Double(last.signal)))
                        Text("dBm")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.inkMuted)
                    }
                }
            }
            
            if #available(iOS 17, macOS 14, *) {
                scalableChart()
            } else {
                pureChart()
            }
            
            HStack {
                SilkscreenLabel(text: "1 Hz · dBm")
                Spacer()
                if let last = environment.chartData.last {
                    SilkscreenLabel(text: last.signal >= -60 ? "Excellent" : (last.signal >= -75 ? "Good" : (last.signal >= -90 ? "Fair" : "Weak")), tint: last.style)
                }
            }
        }
        .padding(.vertical, 6)
        .animation(.smooth, value: environment.chartData.count)
    }
    
    @available(macOS 14.0, *)
    @available(iOS 17.0, *)
    @ViewBuilder
    private func scalableChart() -> some View {
        @Bindable var environment = environment
        pureChart()
            .chartScrollableAxes(.horizontal)
            .chartXScale(domain: [environment.minDate, environment.maxDate], range: .plotDimension(padding: 8))
            .chartXVisibleDomain(length: SignalChartViewModel.Environment.visibleDomain)
            .chartScrollPosition(x: $environment.scrollPosition)
    }
    
    @ViewBuilder
    private func pureChart() -> some View {
        Chart {
            ForEach(environment.chartData) { data in
                AreaMark(
                    x: .value("Time", data.date),
                    yStart: .value("Floor", environment.lowest),
                    yEnd: .value("Signal", data.signal)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(LinearGradient(colors: [Color.nordicGlow.opacity(0.4), Color.nordicGlow.opacity(0.02)], startPoint: .top, endPoint: .bottom))
                
                LineMark(
                    x: .value("Time", data.date),
                    y: .value("Signal", data.signal)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(Color.nordicGlow)
                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .shadow(color: Color.nordicGlow.opacity(0.7), radius: 6)

                if data.id == environment.chartData.last?.id {
                    PointMark(
                        x: .value("Time", data.date),
                        y: .value("Signal", data.signal)
                    )
                    .symbolSize(110)
                    .foregroundStyle(.white)

                    PointMark(
                        x: .value("Time", data.date),
                        y: .value("Signal", data.signal)
                    )
                    .symbolSize(36)
                    .foregroundStyle(data.style)
                }
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis {
            AxisMarks(position: .trailing) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 4]))
                    .foregroundStyle(Color.glassStroke)
                AxisValueLabel()
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(Color.inkFaint)
            }
        }
        .chartYScale(domain: [environment.lowest, environment.highest], range: .plotDimension(padding: 8))
        .frame(height: 180)
    }
}
