//
//  RunningValuesGridItem.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 18/10/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

struct RunningValuesGridItem: View {
    let title: String
    let value: String
    let unit: String?
    
    init(title: String, value: String, unit: String?) {
        self.title = title
        self.value = value
        self.unit = unit
    }
    
    private static let defaultNumberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    init<U: Unit>(title: String, measurement: Measurement<U>, numberFormatter: NumberFormatter? = nil) {
        self.title = title

        let nf = numberFormatter ?? Self.defaultNumberFormatter
        self.value = nf.string(from: NSNumber(floatLiteral: measurement.value)) ?? "-.-"
        self.unit = measurement.unit.symbol
    }
    
    var body: some View {
        StatTile(title: title, value: value, unit: unit)
    }
}

struct GlowArcGauge: View {
    
    let value: String
    let unit: String
    let fraction: Double
    var caption: String
    var code: String?
    var tint: Color = .nordicGlow
    
    private let sweep = 0.75
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .trim(from: 0, to: sweep)
                    .stroke(Color.white.opacity(0.08), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(135))
                
                Circle()
                    .trim(from: 0, to: sweep)
                    .stroke(Color.glassStroke, style: StrokeStyle(lineWidth: 1, dash: [1, 7]))
                    .padding(-12)
                    .rotationEffect(.degrees(135))
                
                Circle()
                    .trim(from: 0, to: sweep * min(max(fraction, 0.001), 1))
                    .stroke(
                        AngularGradient(colors: [tint.opacity(0.35), tint, tint.mix(with: .white, by: 0.4)], center: .center, startAngle: .degrees(0), endAngle: .degrees(270 * min(max(fraction, 0.01), 1))),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .shadow(color: tint.opacity(0.7), radius: 8)
                    .rotationEffect(.degrees(135))
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: fraction)
                
                VStack(spacing: 0) {
                    Text(value)
                        .font(.system(size: 46, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    Text(unit)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.inkMuted)
                }
                .padding(.horizontal, 30)
            }
            .frame(width: 190, height: 190)
            .padding(.bottom, -24)
            
            HStack(spacing: 6) {
                Text(caption)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                if let code {
                    SilkscreenLabel(text: code)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

#Preview {
    List {
        Grid(alignment: .leading) {
            GridRow {
                RunningValuesGridItem(title: "speed", value: "12.0", unit: "mph")
                Spacer()
                RunningValuesGridItem(title: "total distance", measurement: Measurement<UnitLength>(value: 10.3, unit: .meters))
            }
            GridRow {
                RunningValuesGridItem(title: "total distance", measurement: Measurement<UnitLength>(value: 103, unit: .meters))
                Spacer()
                RunningValuesGridItem(title: "speed", value: "1", unit: "mph")
            }
        }
    }
}
