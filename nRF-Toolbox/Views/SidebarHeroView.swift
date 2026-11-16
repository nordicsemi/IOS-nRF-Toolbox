import SwiftUI
import iOS_Common_Libraries

struct SidebarHeroView: View {

    let connectedCount: Int
    var appearances: [ServiceAppearance] = []
    let onScan: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Color.nordicBlue.opacity(0.5), .clear], center: .center, startRadius: 4, endRadius: 70))
                    .frame(width: 150, height: 150)
                    .blur(radius: 10)
                AppIconView()
                    .frame(width: 68, height: 68)
                    .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous).strokeBorder(.white.opacity(0.35), lineWidth: 0.75))
                    .background {
                        ChipPins(count: 4, tint: .nordicGlow, length: 6)
                            .padding(.vertical, 16)
                            .frame(width: 68 + 12, height: 68)
                    }
                    .shadow(color: Color.nordicBlue.opacity(0.5), radius: 16, y: 6)
            }
            .frame(height: 104)

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(connectedCount)")
                    .font(.system(size: 46, weight: .bold))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(connectedCount)))
                Text(connectedCount == 1 ? "device connected" : "devices connected")
                    .font(.title3.weight(.bold))
            }
            .foregroundStyle(.white)

            Text(connectedCount == 0 ? "Bluetooth LE toolkit for your devices" : "Tap a device below to see its data")
                .font(.subheadline)
                .foregroundStyle(Color.inkMuted)

            if !appearances.isEmpty {
                HStack(spacing: 6) {
                    ForEach(Array(appearances.prefix(6).enumerated()), id: \.offset) { _, appearance in
                        GlyphTile(appearance: appearance, size: 30)
                            .transition(.scale.combined(with: .opacity))
                    }
                    if appearances.count > 6 {
                        Text("+\(appearances.count - 6)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(Color.glassFill, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }
                .padding(.top, 4)
            }

            Button(action: onScan) {
                Label("Scan for Devices", systemImage: "dot.radiowaves.left.and.right")
            }
            .buttonStyle(PrimaryCapsuleButtonStyle())
            .padding(.top, 10)
            .padding(.horizontal, 24)
            .accessibilityIdentifier("heroScanButton")

            SilkscreenLabel(text: "Nordic Semiconductor · nRF Toolbox")
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 6)
        .animation(.snappy, value: connectedCount)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
    }
}
