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
                            Image(systemName: presets.commands[row * 3 + col].symbol)
                                .symbolRenderingMode(.hierarchical)
                                .font(.system(size: 26, weight: .semibold))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                        .simultaneousGesture(LongPressGesture().onEnded { _ in
                            onLongPress(row * 3 + col)
                        })
                        .simultaneousGesture(TapGesture().onEnded {
                            onTap(row * 3 + col)
                        })
                        .tint(presets.commands[row * 3 + col].data != nil ? .accentColor : .secondary)
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.roundedRectangle(radius: 16))
                        .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
    }
}
