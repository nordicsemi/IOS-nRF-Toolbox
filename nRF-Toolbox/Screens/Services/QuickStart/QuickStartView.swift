//
//  QuickStartView.swift
//  nRF-Toolbox
//
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

// MARK: - QuickStartView

struct QuickStartView: View {

    // MARK: Properties

    let viewModel: QuickStartViewModel

    // MARK: view

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                RadialGradient(colors: [Color.nordicPower.opacity(0.35), .clear], center: .center, startRadius: 4, endRadius: 150)
                Image(viewModel.board.imageName)
                    .resizable()
                    .scaledToFit()
                    .padding(18)
                    .shadow(color: .black.opacity(0.4), radius: 14, y: 8)
            }
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.04))
                    .overlay {
                        CircuitTraces(spacing: 18)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(Color.glassStroke, lineWidth: 0.75)
                    }
            }
            .overlay(alignment: .topLeading) {
                SilkscreenLabel(text: viewModel.board.displayName)
                    .padding(12)
            }
            .overlay(alignment: .topTrailing) {
                CornerMark()
                    .stroke(Color.nordicPower.opacity(0.6), lineWidth: 1)
                    .frame(width: 10, height: 10)
                    .padding(12)
            }
            
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.title3)
                    .foregroundStyle(Color.nordicPower.mix(with: .white, by: 0.2))
                Text("Congratulations! You have successfully connected to the Bluetooth Quick Start sample on \(viewModel.board.displayName).")
                    .font(.footnote)
                    .foregroundStyle(Color.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 6)
    }
}
