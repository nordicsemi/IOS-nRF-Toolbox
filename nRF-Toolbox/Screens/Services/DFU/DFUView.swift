//
//  DFUView.swift
//  nRF-Toolbox
//
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - DFUView

struct DFUView: View {

    // MARK: Constants

    /// The nRF DFU app has no URL scheme that could open it, so the button opens its page on the App Store.
    private static let appURL = URL(string: "https://apps.apple.com/app/nrf-device-firmware-update/id1624454660")!

    // MARK: Environment

    @Environment(\.openURL) private var openURL

    // MARK: Properties

    let service: DFUService

    // MARK: view

    var body: some View {
        VStack(spacing: 14) {
            DFULogo(size: 56)
                .foregroundStyle(Color.nordicBlue.mix(with: .white, by: 0.1))
                .shadow(color: Color.nordicBlue.opacity(0.45), radius: 12)

            Text("\(service.name) is not supported")
                .font(.headline)
                .foregroundStyle(.white)

            Text("\(service.name) service is not available in the current version of the app. Please use the nRF DFU app from Nordic Semiconductor to update your device’s firmware.")
                .font(.subheadline)
                .foregroundStyle(Color.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)

        Button {
            openURL(Self.appURL)
        } label: {
            Label {
                Text("Open nRF DFU")
            } icon: {
                DFULogo(size: 22)
            }
        }
        .buttonStyle(PrimaryCapsuleButtonStyle())
        .listRowSeparator(.hidden)
    }
}

// MARK: - DFULogo

private struct DFULogo: View {

    let size: CGFloat

    var body: some View {
        Image("DFU")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

// MARK: - Preview

#Preview {
    List {
        Section {
            DFUView(service: .legacy)
        } header: {
            ServiceSectionHeader(title: "Legacy DFU", appearance: ServiceAppearance(DFUViewModel(service: .legacy)))
        }

        Section {
            DFUView(service: .secure)
        } header: {
            ServiceSectionHeader(title: "Secure DFU", appearance: ServiceAppearance(DFUViewModel(service: .secure)))
        }
    }
    .listStyle(.insetGrouped)
    .oceanScreen()
    .preferredColorScheme(.dark)
}
