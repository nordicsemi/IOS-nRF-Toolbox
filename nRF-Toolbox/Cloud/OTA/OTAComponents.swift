//
//  OTAComponents.swift
//  nRF-Toolbox
//
//  Created by Sylwester Zielinski on 29/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

struct FirmwareStatusCard: View {

    let phase: OTAPhase
    let title: String
    let installedVersion: String?
    let newVersion: String?
    let progress: Double?
    let step: String?

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            ZStack {
                if phase.isWorking {
                    ProgressRing(progress: progress, tint: phase.tint, lineWidth: 5)
                } else {
                    Circle()
                        .fill(phase.tint.opacity(0.14))
                }

                if let progress, phase == .updating {
                    Text(progress, format: .percent.precision(.fractionLength(0)))
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(phase.tint)
                        .contentTransition(.numericText(value: progress))
                } else {
                    Image(systemName: phase.icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(phase.tint.gradient)
                        .contentTransition(.symbolEffect(.replace))
                        .symbolEffect(.pulse, isActive: phase == .verifying)
                }
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.body.weight(.semibold))
                    .contentTransition(.interpolate)

                Text(step ?? phase.subtitle)
                    .font(.footnote)
                    .foregroundStyle(Color.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.interpolate)

                if installedVersion != nil || newVersion != nil {
                    HStack(spacing: 6) {
                        if let installedVersion {
                            VersionChip(text: installedVersion, tint: newVersion == nil ? phase.tint : Color.inkMuted)
                        }
                        if let newVersion {
                            Image(systemName: "arrow.right")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Color.inkFaint)
                            VersionChip(text: newVersion, tint: .indigo, prominent: true)
                        }
                    }
                    .padding(.top, 2)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
        .animation(.smooth, value: progress)
        .animation(.smooth, value: phase)
    }
}
