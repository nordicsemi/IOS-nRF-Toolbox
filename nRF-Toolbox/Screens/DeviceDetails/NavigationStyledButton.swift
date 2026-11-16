//
//  NavigationStyledButton.swift
//  nRF Toolbox
//
//  Created by Sylwester Zielinski on 07/07/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

// MARK: - DeviceScreen

struct NavigationStyledButton: View {
    let title: String
    let systemImage: String
    var tint: Color = .accentColor
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                TileLabel(title: LocalizedStringKey(title), systemImage: systemImage, tint: tint)
                    .foregroundStyle(.primary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
