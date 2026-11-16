//
//  SequenceItemView.swift
//  nRF Toolbox
//
//  Created by Sylwester Zieliński on 07/11/2025.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

// MARK: - SequenceItemView

struct SequenceItemView : View {
    
    @Binding var item: UARTSequenceItem
    
    private var value: Binding<Float> {
        Binding<Float>(
            get: {
                if case let .delay(delay) = item {
                    return Float(delay)
                }
                return 0
            },
            set: { newValue in
                if case .delay = item {
                    item = .delay(newValue)
                }
            }
        )
    }
    
    var body: some View {
        switch item {
        case .delay(let delayValue):
            VStack(alignment: .leading) {
                HStack {
                    Label("Delay", systemImage: "timer")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Text("\(Int(value.wrappedValue)) s")
                        .font(.headline.monospaced().weight(.bold))
                        .foregroundStyle(Color.nordicSand)
                        .contentTransition(.numericText())
                }
                Slider(value: value, in: 0...30, step: 1) {
                    EmptyView()
                } minimumValueLabel: {
                    Text("0 s")
                        .font(.caption)
                        .foregroundStyle(Color.inkMuted)
                } maximumValueLabel: {
                    Text("30 s")
                        .font(.caption)
                        .foregroundStyle(Color.inkMuted)
                }
                .tint(.nordicSand)
                .onChange(of: value.wrappedValue) {
                    self.value.wrappedValue = value.wrappedValue
                }
                .doOnce {
                    value.wrappedValue = delayValue
                }
                Text("Selected value: \(Int(value.wrappedValue)) s")
                    .font(.caption)
                    .foregroundStyle(Color.inkFaint)
            }

        case .command(let preset):
            HStack(spacing: 10) {
                IconTile(systemName: preset.symbol, tint: .nordicBlue, size: 26)
                Text(preset.toString() ?? "N/A")
                    .font(.body.monospaced())
                    .foregroundStyle(.white)
                Spacer()
                SilkscreenLabel(text: "TX")
            }
        }
    }
}
