import SwiftUI
import iOS_Common_Libraries

struct SidebarHeroView: View {

    let connectedCount: Int
    var appearances: [ServiceAppearance] = []
    let onScan: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                AppIconView()
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.white.opacity(0.4), lineWidth: 0.75))
                    .shadow(color: .black.opacity(0.2), radius: 8, y: 4)

                VStack(alignment: .leading, spacing: 2) {
                    Text(headline)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .contentTransition(.numericText(value: Double(connectedCount)))
                    Text(connectedCount == 0 ? "Bluetooth LE toolkit for your devices" : "Tap a device below to see its data")
                        .font(.subheadline)
                        .opacity(0.85)
                }
                .foregroundStyle(.white)
                
                Spacer(minLength: 0)
            }
            
            if !appearances.isEmpty {
                HStack(spacing: -10) {
                    ForEach(Array(appearances.prefix(6).enumerated()), id: \.offset) { index, appearance in
                        GlyphTile(appearance: appearance, size: 34)
                            .overlay(RoundedRectangle(cornerRadius: 34 * 0.28, style: .continuous).strokeBorder(.white, lineWidth: 2))
                            .zIndex(Double(10 - index))
                            .transition(.scale.combined(with: .opacity))
                    }
                    if appearances.count > 6 {
                        Text("+\(appearances.count - 6)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 34, height: 34)
                            .background(.white.opacity(0.25), in: RoundedRectangle(cornerRadius: 34 * 0.28, style: .continuous))
                            .padding(.leading, 16)
                    }
                }
                .padding(.leading, 2)
            }

            Button(action: onScan) {
                Label("Scan for Devices", systemImage: "dot.radiowaves.left.and.right")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(Color.nordicBlueslate)
                    .background(.white, in: Capsule(style: .continuous))
                    .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
            }
            .buttonStyle(PressableCardStyle())
            .accessibilityIdentifier("heroScanButton")
        }
        .padding(18)
        .background {
            ZStack {
                LivingGradient(colors: [.nordicBlue, .nordicBlueslate, .nordicLake], speed: 0.18)
                Image(systemName: "dot.radiowaves.left.and.right")
                    .font(.system(size: 160, weight: .bold))
                    .foregroundStyle(.white.opacity(0.07))
                    .offset(x: 120, y: -10)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: Color.nordicBlue.opacity(0.3), radius: 16, y: 8)
        .animation(.snappy, value: connectedCount)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 8, trailing: 0))
    }

    private var headline: String {
        switch connectedCount {
        case 0: "No devices connected"
        case 1: "1 device connected"
        default: "\(connectedCount) devices connected"
        }
    }
}
