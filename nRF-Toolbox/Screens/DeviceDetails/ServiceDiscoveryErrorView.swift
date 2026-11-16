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
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(Color.nordicSun)
                .frame(width: 88, height: 88)
                .background(Circle().fill(Color.nordicSun.opacity(0.18)))
                .padding(.top, 8)
            
            VStack(spacing: 8) {
                Text("Services could not be set up")
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
                
                Text("Connection to the peripheral was successful, but the app was unable to set up its dedicated services.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Possible reasons")
                    .font(.subheadline.weight(.semibold))
                
                Text("One of the reasons may be an outdated cache. If you installed new firmware on your old peripheral, the old services and characteristics might still be cached on your phone. Try toggling Bluetooth off and on in your phone's settings, then reconnect to the peripheral.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(uiColor: .tertiarySystemFill))
            )
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 16)
    }
}

#Preview {
    ServiceDiscoveryErrorView()
}
