//
//  UARTPresetControlView.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 13/5/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries
import TipKit

// MARK: - UARTPresetControlView

struct UARTPresetControlView: View {
    
    // MARK: EnvironmentObject
    
    @Environment(UARTViewModel.self) private var viewModel: UARTViewModel
    
    // MARK: Properties
    
    private let presets: UARTPresets
    
    // MARK: Init
    
    init(_ presets: UARTPresets) {
        self.presets = presets
    }
    
    // MARK: view
    
    var body: some View {
        HStack(spacing: 16) {
            UARTPresetsGridView(presets: presets, onTap: { i in
                viewModel.runCommand(presets.commands[i])
            }, onLongPress: { i in
                // No-op.
            })
            .aspectRatio(1, contentMode: .fit)
            .padding(.vertical, 8)

            VStack(spacing: 16) {
                ShareLink(item: viewModel.selectedPresets.url) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.title3)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(GlassCircleButtonStyle())
                
                Button {
                    viewModel.showEditPresetsSheet = true
                } label: {
                    Image(systemName: "gear")
                        .font(.title3)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(GlassCircleButtonStyle())

                if viewModel.isPlayInProgress {
                    Button {
                        viewModel.stop()
                    } label: {
                        Image(systemName: "stop")
                            .font(.title3)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(GlassCircleButtonStyle(tint: .nordicRed))
                    .environment(\.isEnabled, true)
                } else {
                    Button {
                        viewModel.play()
                    } label: {
                        Image(systemName: "play")
                            .font(.title3)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(GlassCircleButtonStyle(tint: .nordicGlow))
                }
            }
        }
    }
}


struct GlassCircleButtonStyle: ButtonStyle {
    
    var tint: Color = .white
    
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(tint == .white ? Color.white : tint.mix(with: .white, by: 0.25))
            .background {
                Circle()
                    .fill(tint == .white ? Color.white.opacity(0.08) : tint.opacity(0.18))
                    .overlay(Circle().strokeBorder(tint == .white ? Color.glassStroke : tint.opacity(0.4), lineWidth: 0.75))
            }
            .opacity(isEnabled ? 1 : 0.4)
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
