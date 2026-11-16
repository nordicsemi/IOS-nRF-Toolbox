//
//  GlucoseMeasurementView.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 11/6/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - GlucoseMeasurementView

struct GlucoseMeasurementView: View {
    
    // MARK: Private Properties
    
    private let sequenceNumber: Int
    private let measurement: Measurement<UnitConcentrationMass>?
    private let sensor: String?
    private let location: String?
    private let status: String?
    private let dateString: String
    
    // MARK: init
    
    init(sequenceNumber: Int, measurement: Measurement<UnitConcentrationMass>?,
         sensor: String? = nil, location: String? = nil, status: String? = nil,
         dateString: String) {
        self.sequenceNumber = sequenceNumber
        self.measurement = measurement
        self.sensor = sensor
        self.location = location
        self.status = status
        self.dateString = dateString
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            IconTile(systemName: "drop.fill", tint: .orange, size: 38)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    if let measurement {
                        Text(String(format: "%.2f", measurement.value))
                            .font(.system(size: 28, weight: .bold))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                        Text(measurement.unit.symbol)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.inkMuted)
                    } else {
                        Text("N/A")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(Color.inkMuted)
                    }
                    
                    Spacer()
                    
                    SilkscreenLabel(text: "SEQ \(sequenceNumber)", tint: .nordicSand)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    if let sensor {
                        Label(sensor, systemImage: "tag.fill")
                    }
                    
                    if let location {
                        Label(location, systemImage: "figure.dance")
                    }
                    
                    if let status {
                        Label(status, systemImage: "info.bubble.fill")
                    }
                    
                    Label(dateString, systemImage: "clock.fill")
                }
                .font(.footnote)
                .labelStyle(.fixedIconSize(CGSize(asSquare: 14.0)))
                .foregroundStyle(Color.inkMuted)
            }
        }
        .padding(.vertical, 6)
    }
}


extension LabelStyle where Self == FixedIconSize {
    
    static func fixedIconSize(_ iconSize: CGSize) -> FixedIconSize {
        return FixedIconSize(iconSize)
    }
}

struct FixedIconSize: LabelStyle {
    
    // MARK: Private Properties
    
    private let iconSize: CGSize
    
    // MARK: init
    
    init(_ iconSize: CGSize) {
        self.iconSize = iconSize
    }
    
    // MARK: body
    
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline) {
            configuration.icon
                .frame(size: iconSize)
            
            configuration.title
        }
    }
}
