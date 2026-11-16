import SwiftUI

struct ScannerHeroView: View {

    let count: Int

    var body: some View {
        VStack(spacing: 6) {
            SonarView(tint: .nordicBlue)
                .frame(width: 170, height: 170)

            Text("\(count)")
                .font(.system(size: 54, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(.white)
                .contentTransition(.numericText(value: Double(count)))

            Text(count == 1 ? "Device nearby" : "Devices nearby")
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)

            Text(count == 0 ? "Make sure your device is powered on and advertising." : "Scanning for Bluetooth LE advertisements")
                .font(.subheadline)
                .foregroundStyle(Color.inkMuted)
                .multilineTextAlignment(.center)

            SilkscreenLabel(text: "2.4 GHz · 40 channels · passive scan")
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 10)
        .animation(.snappy, value: count)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets())
    }
}
