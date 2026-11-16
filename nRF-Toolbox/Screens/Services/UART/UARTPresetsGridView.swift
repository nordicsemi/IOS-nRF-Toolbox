//
//  UARTPresetsGridView.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 14/5/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - UARTPresetsGridView

struct UARTPresetsGridView: View {
    
    // MARK: Properties
    
    let presets: UARTPresets
    let onTap: (Int) -> Void
    let onLongPress: (Int) -> Void
    
    // MARK: view
    
    var body: some View {
        Grid(alignment: .center, horizontalSpacing: 12, verticalSpacing: 12) {
            ForEach(0..<3) { row in
                GridRow {
                    ForEach(0..<3) { col in
                        Button {
                            // No-op.
                            // Keep as a no-op so both long press and tap work.
                        } label: {
                            PresetKey(symbol: presets.commands[row * 3 + col].symbol,
                                      index: row * 3 + col,
                                      isAssigned: presets.commands[row * 3 + col].data != nil)
                        }
                        .simultaneousGesture(LongPressGesture().onEnded { _ in
                            onLongPress(row * 3 + col)
                        })
                        .simultaneousGesture(TapGesture().onEnded {
                            onTap(row * 3 + col)
                        })
                        .buttonStyle(PresetKeyButtonStyle())
                        .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
    }
}


private struct PresetKey: View {
    
    let symbol: String
    let index: Int
    let isAssigned: Bool
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isAssigned
                      ? AnyShapeStyle(LinearGradient(colors: [Color.nordicBlue.opacity(0.45), Color.nordicBlue.opacity(0.18)], startPoint: .top, endPoint: .bottom))
                      : AnyShapeStyle(Color.white.opacity(0.05)))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(isAssigned ? Color.nordicGlow.opacity(0.45) : Color.glassStroke, lineWidth: 0.75)
                }
            
            Image(systemName: symbol)
                .symbolRenderingMode(.hierarchical)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(isAssigned ? Color.white : Color.inkFaint)
                .shadow(color: isAssigned ? Color.nordicGlow.opacity(0.6) : .clear, radius: 6)
        }
        .overlay(alignment: .topLeading) {
            Text(String(format: "%02d", index + 1))
                .font(.system(size: 8, weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.inkFaint)
                .padding(6)
        }
        .background {
            ChipPins(count: 3, tint: isAssigned ? .nordicGlow : .white, length: 3)
                .padding(.vertical, 14)
                .padding(.horizontal, -3)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct PresetKeyButtonStyle: ButtonStyle {
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .brightness(configuration.isPressed ? 0.1 : 0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
