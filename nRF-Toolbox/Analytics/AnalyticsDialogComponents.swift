//
//  AnalyticsDialogComponents.swift
//  nRF Toolbox
//
//  Created by Sylwester Zielinski on 07/08/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

// MARK: - AnalyticsHeroHeader

struct AnalyticsHeroHeader: View {

    let icon: String
    let tint: Color
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [tint.opacity(0.5), .clear], center: .center, startRadius: 4, endRadius: 80))
                    .frame(width: 170, height: 170)
                    .blur(radius: 10)

                GlowCurveView(values: [0.2, 0.35, 0.3, 0.55, 0.5, 0.75, 0.68, 0.9], range: 0...1, tint: tint.mix(with: .nordicGlow, by: 0.4), lineWidth: 2.5)
                    .frame(width: 170, height: 70)
                    .offset(y: 34)
                    .opacity(0.7)
                    .mask(RadialGradient(colors: [.white, .clear], center: .center, startRadius: 30, endRadius: 90))

                ChipGlyph(image: Image(systemName: icon), tint: tint, size: 76, scale: 0.46)
                    .contentTransition(.symbolEffect(.replace))
                    .shadow(color: tint.opacity(0.55), radius: 16)
            }
            .frame(height: 140)

            VStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Color.inkMuted)
                    .multilineTextAlignment(.center)
            }

            SilkscreenLabel(text: "Anonymous · Opt-in · Firebase")
        }
    }
}

// MARK: - AnalyticsInfoCards

struct AnalyticsInfoCards: View {

    var body: some View {
        VStack(spacing: 12) {
            AnalyticsInfoCard(
                icon: "hand.tap.fill",
                tint: .nordicBlue,
                title: AnalyticsString.collectTitle.rawValue,
                message: AnalyticsString.collectBody.rawValue
            )

            AnalyticsInfoCard(
                icon: "lightbulb.fill",
                tint: .nordicSun,
                title: AnalyticsString.useTitle.rawValue,
                message: AnalyticsString.useBody.rawValue
            )

            AnalyticsInfoCard(
                icon: "lock.shield.fill",
                tint: .nordicGrass,
                title: AnalyticsString.shareTitle.rawValue,
                message: AnalyticsString.shareBody.rawValue
            )
        }
    }
}

// MARK: - AnalyticsInfoCard

struct AnalyticsInfoCard: View {

    let icon: String
    let tint: Color
    let title: LocalizedStringKey
    let message: LocalizedStringKey

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            IconTile(systemName: icon, tint: tint, size: 36)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                Text(message)
                    .font(.footnote)
                    .foregroundStyle(Color.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .analyticsCardBackground()
    }
}

// MARK: - Card Background

extension View {

    func analyticsCardBackground() -> some View {
        glassCard()
    }

    func analyticsDialogBackground() -> some View {
        background(OceanBackground())
            .toolbarBackground(.hidden, for: .navigationBar)
            .presentationBackground {
                OceanBackground(showsTraces: false)
            }
            .presentationCornerRadius(34)
    }
}

// MARK: - Button Styles

struct AnalyticsFilledButtonStyle: ButtonStyle {

    var background: Color = .nordicBlue

    func makeBody(configuration: Configuration) -> some View {
        PrimaryCapsuleButtonStyle(tint: background).makeBody(configuration: configuration)
    }
}

struct AnalyticsPlainButtonStyle: ButtonStyle {

    var foreground: Color = .inkMuted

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

// MARK: - Bottom Action Bar

struct AnalyticsActionBar<Content: View>: View {

    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 12) {
            content
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 8)
        .background {
            LinearGradient(colors: [Color.oceanShallow.opacity(0), Color.oceanShallow.opacity(0.92), Color.oceanShallow], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        }
    }
}
