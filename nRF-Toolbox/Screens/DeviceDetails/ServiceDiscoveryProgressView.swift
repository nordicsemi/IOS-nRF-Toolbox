//
//  ServiceDiscoveryProgressView.swift
//  nRF Toolbox
//
//  Created by Sylwester Zielinski on 22/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - ServiceDiscoveryProgressView

struct ServiceDiscoveryProgressView: View {

    // MARK: Private Properties

    @State private var isPulsing = false

    // MARK: view

    var body: some View {
        VStack(spacing: 20) {
            SonarView(tint: .nordicBlue, symbol: "antenna.radiowaves.left.and.right")
                .frame(width: 150, height: 150)
                .padding(.top, 8)

            VStack(spacing: 8) {
                Text("Setting up your device")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)

                Text("Discovering services and preparing the connection. This usually takes a few seconds.")
                    .font(.footnote)
                    .foregroundStyle(Color.inkMuted)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }

            HStack(spacing: 8) {
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(Color.nordicGlow)
                SilkscreenLabel(text: "Services · Characteristics · Descriptors")
            }
            .opacity(isPulsing ? 1 : 0.7)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
        .listRowInsets(EdgeInsets())
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
        .accessibilityElement(children: .combine)
    }
}
