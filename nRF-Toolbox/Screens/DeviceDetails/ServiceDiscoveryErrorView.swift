//
//  MissingCharacteristicsView.swift
//  nRF Toolbox
//
//  Created by Sylwester Zielinski on 19/12/2025.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

struct ServiceDiscoveryErrorView : View {
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Color.nordicSun.opacity(0.4), .clear], center: .center, startRadius: 4, endRadius: 70))
                    .frame(width: 150, height: 150)
                    .blur(radius: 8)
                IconTile(systemName: "exclamationmark.triangle.fill", tint: .nordicSun, size: 72)
            }
            .frame(height: 110)
            .padding(.top, 8)
            
            VStack(spacing: 8) {
                Text("Services could not be set up")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                
                Text("Connection to the peripheral was successful, but the app was unable to set up its dedicated services.")
                    .font(.subheadline)
                    .foregroundStyle(Color.inkMuted)
                    .multilineTextAlignment(.center)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Possible reasons")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.nordicSand)
                    Spacer()
                    SilkscreenLabel(text: "GATT cache")
                }
                
                Text("One of the reasons may be an outdated cache. If you installed new firmware on your old peripheral, the old services and characteristics might still be cached on your phone. Try toggling Bluetooth off and on in your phone's settings, then reconnect to the peripheral.")
                    .font(.footnote)
                    .foregroundStyle(Color.inkMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.nordicSun.opacity(0.1))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.nordicSun.opacity(0.3), lineWidth: 0.75))
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 16)
    }
}

#Preview {
    ServiceDiscoveryErrorView()
}
