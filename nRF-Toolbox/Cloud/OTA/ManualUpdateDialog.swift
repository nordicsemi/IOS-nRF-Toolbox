//
//  ManualUpdateDialog.swift
//  nRF-Toolbox
//
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

// MARK: - View

extension View {

    /// Shows the "device is not set up with nRF Cloud OTA" dialog in the Ocean theme.
    ///
    /// Attach it to the one view that opens the dialog. A modifier applied to a `Section` would be applied to every row of it.
    func manualUpdateDialog(isPresented: Binding<Bool>) -> some View {
        modifier(ManualUpdateDialogModifier(isPresented: isPresented))
    }
}

// MARK: - ManualUpdateDialogModifier

private struct ManualUpdateDialogModifier: ViewModifier {

    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $isPresented) {
                ManualUpdateDialog()
                    .presentationBackground(.clear)
            }
            // The dialog fades and scales in on its own, so the slide-up of the cover is switched off.
            .transaction(value: isPresented) { $0.disablesAnimations = true }
    }
}

// MARK: - ManualUpdateDialog

private struct ManualUpdateDialog: View {

    private static let nRFCloudOTAURL = URL(string: "https://nrfcloud.nordicsemi.com/update/")!
    private static let nRFCloudOTADocsURL = URL(string: "https://docs.nrfcloud.com/docs/platform/ota")!

    /// nRF Connect Device Manager for iOS has no URL scheme that could launch it, so its App Store page is opened.
    private static let deviceManagerURL = URL(string: "https://apps.apple.com/app/nrf-connect-device-manager/id1519423539")!

    // MARK: Environment

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    // MARK: State

    @State private var isShown = false
    @State private var isClosing = false

    // MARK: view

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .opacity(isShown ? 1 : 0)
                .onTapGesture { close() }
                .accessibilityHidden(true)

            card
                .padding(20)
                .opacity(isShown ? 1 : 0)
                .scaleEffect(isShown ? 1 : 0.92)
        }
        .accessibilityAction(.escape) { close() }
        .onAppear {
            withAnimation(.smooth(duration: 0.3)) {
                isShown = true
            }
        }
    }

    // MARK: card

    private var card: some View {
        ViewThatFits(in: .vertical) {
            content

            // Large Dynamic Type or landscape: the text scrolls instead of being cut off.
            ScrollView {
                content
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .padding(24)
        .frame(maxWidth: 400)
        .background {
            ZStack {
                OceanBackground(showsTraces: false)

                LinearGradient(colors: [Color.glassHighlight, .clear], startPoint: .top, endPoint: .center)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(Color.glassStroke, lineWidth: 0.75)
        }
        .shadow(color: .black.opacity(0.45), radius: 30, y: 12)
        .accessibilityAddTraits(.isModal)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 12) {
                GlyphTile(appearance: .cloud, size: 40)

                Text("nRF Cloud OTA")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("This device is not set up with nRF Cloud OTA.")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                Text(explanation)
                    .font(.subheadline)
                    .foregroundStyle(Color.inkMuted)
                    .tint(Color.nordicGlow)
            }

            actions
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The underlined link opens the nRF Cloud OTA website and, as on Android, leaves the dialog open.
    private var explanation: AttributedString {
        var text = AttributedString("nRF Cloud OTA")
        text.link = Self.nRFCloudOTAURL
        text.underlineStyle = Text.LineStyle.single
        text.foregroundColor = Color.nordicGlow
        text.append(AttributedString(
            " delivers firmware updates over the air, with staged rollouts and monitoring. "
            + "Set it up to update the firmware from nRF Toolbox, or use the nRF Connect Device Manager app."
        ))
        return text
    }

    // MARK: actions

    private var actions: some View {
        VStack(spacing: 4) {
            Button {
                close(opening: Self.deviceManagerURL)
            } label: {
                Label("Open nRF Connect Device Manager", systemImage: "arrow.up.forward.app.fill")
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
            }
            .buttonStyle(PrimaryCapsuleButtonStyle(tint: .indigo))

            HStack(spacing: 8) {
                Button("Read more") {
                    close(opening: Self.nRFCloudOTADocsURL)
                }
                .buttonStyle(ManualUpdateDialogTextButtonStyle(foreground: .nordicGlow))

                Button("Cancel", role: .cancel) {
                    close()
                }
                .buttonStyle(ManualUpdateDialogTextButtonStyle(foreground: .inkMuted))
            }
        }
    }

    /// Fades the dialog out, then opens `url` (if any) and removes the cover without the system slide-down.
    private func close(opening url: URL? = nil) {
        guard !isClosing else { return }
        isClosing = true

        withAnimation(.easeIn(duration: 0.18)) {
            isShown = false
        } completion: {
            if let url {
                openURL(url)
            }

            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                dismiss()
            }
        }
    }
}

// MARK: - ManualUpdateDialogTextButtonStyle

private struct ManualUpdateDialogTextButtonStyle: ButtonStyle {

    var foreground: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        OceanBackground()
        ManualUpdateDialog()
    }
    .preferredColorScheme(.dark)
}

#Preview("Large text") {
    ZStack {
        OceanBackground()
        ManualUpdateDialog()
    }
    .preferredColorScheme(.dark)
    .dynamicTypeSize(.accessibility3)
}
