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
        VStack(spacing: 12) {
            Image(viewModel.board.imageName)
                .resizable()
                .scaledToFit()
                .padding(12)
                .padding(.horizontal, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(uiColor: .tertiarySystemFill))
                )
            
            Label {
                Text("Congratulations! You have successfully connected to the Bluetooth Quick Start sample on \(viewModel.board.displayName).")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } icon: {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(Color.nordicPower)
            }
        }
    }
}
