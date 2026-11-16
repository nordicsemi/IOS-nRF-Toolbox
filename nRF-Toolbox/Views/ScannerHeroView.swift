import SwiftUI

struct ScannerHeroView: View {

    let count: Int

    var body: some View {
        VStack(spacing: 10) {
            SonarView()
                .frame(width: 150, height: 150)

            Text("Looking for devices")
                .font(.system(.title3, design: .rounded).weight(.bold))

            Text(count == 0 ? "Make sure your device is powered on and advertising." : (count == 1 ? "1 device nearby" : "\(count) devices nearby"))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .contentTransition(.numericText(value: Double(count)))
                .animation(.snappy, value: count)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets())
    }
}
