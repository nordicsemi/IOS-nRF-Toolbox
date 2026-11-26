

import SwiftUI
import iOS_Common_Libraries


struct BloodPressureView: View {
    
    @Environment(BloodPressureViewModel.self) private var viewModel: BloodPressureViewModel
    
    var body: some View {
        if let currentValue = viewModel.currentValue {
            BloodPressureGrid(currentValue)
        } else {
            OceanEmptyState(symbol: "drop.fill", tint: .purple, title: "No Data", message: "No Blood Pressure Data Available. You may press Button 1 on your DevKit to generate some Data.", code: "BP Measurement · 0x2A35")
        }
        
        if (!viewModel.features.isEmpty) {
            VStack(alignment: .leading, spacing: 10) {
                SilkscreenLabel(text: "Supported features · 0x2A49")
                
                FlowLayout(spacing: 6, lineSpacing: 6) {
                    ForEach(viewModel.features.toArray(), id: \.bitwiseValue) { feature in
                        StatusPill(text: LocalizedStringKey(feature.description), systemImage: "checkmark", tint: .nordicGlow)
                    }
                }
            }
            .padding(.vertical, 6)
        }
    }
}
 

struct BloodPressureGrid: View {
    
    private static let timestampFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a, dd/MM/yyyy"
        return formatter
    }()
    
    private let measurement: BloodPressureMeasurement
    
    init(_ measurement: BloodPressureMeasurement) {
        self.measurement = measurement
    }
    
    var body: some View {
        VStack(spacing: 14) {
            VStack(spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text(String(format: "%.0f", measurement.systolicPressure.value))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText(value: measurement.systolicPressure.value))
                    Text("/")
                        .foregroundStyle(Color.inkFaint)
                    Text(String(format: "%.0f", measurement.diastolicPressure.value))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText(value: measurement.diastolicPressure.value))
                    Text(" " + measurement.systolicPressure.unit.symbol)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.inkMuted)
                }
                .font(.system(size: 54, weight: .bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                
                Text("Systolic / Diastolic")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.inkMuted)
            }
            .frame(maxWidth: .infinity)
            
            PressureRangeBar(systolic: measurement.systolicPressure.value,
                             diastolic: measurement.diastolicPressure.value,
                             mean: measurement.meanArterialPressure.value)
            
            NumberedColumnGrid(columns: 2, data: Array(attributes.dropFirst(2))) { item in
                StatTile(title: item.title, value: item.value, unit: item.unit,
                         systemImage: icon(for: item.title), tint: tint(for: item.title))
            }
            
            if measurement.status?.isEmpty == false {
                FlowLayout(spacing: 6, lineSpacing: 6) {
                    ForEach(measurement.status?.bitsetMembers() ?? [], id: \.bitwiseValue) { feature in
                        StatusPill(text: LocalizedStringKey(feature.description), systemImage: "exclamationmark.triangle.fill", tint: .nordicFall)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.vertical, 8)
        
        if let date = measurement.date {
            LabeledContent {
                Text(Self.timestampFormatter.string(from: date))
            } label: {
                TileLabel(title: "Timestamp", systemImage: "stopwatch", tint: .nordicMiddleGrey)
            }
            .alignmentGuide(.listRowSeparatorLeading) { d in
                d[.leading]
            }
        }
    }
    
    private func icon(for title: String) -> String {
        switch title {
        case "Heart Rate": "heart.fill"
        case "Mean Arterial Pressure": "waveform.path.ecg"
        default: "drop.fill"
        }
    }
    
    private func tint(for title: String) -> Color {
        switch title {
        case "Heart Rate": .red
        case "Mean Arterial Pressure": .nordicGlow
        default: .purple
        }
    }
    
    private var attributes: [RunningAttribute] {
        var items = [RunningAttribute]()
        
        let systolicKey = "Systolic"
        items.append(RunningAttribute(title: systolicKey, value: String(format: "%.1f", measurement.systolicPressure.value), unit: measurement.systolicPressure.unit.symbol))

        let diastolicKey = "Diastolic"
        items.append(RunningAttribute(title: diastolicKey, value: String(format: "%.1f", measurement.diastolicPressure.value), unit: measurement.diastolicPressure.unit.symbol))
        
        let meanArterialPressureKey = "Mean Arterial Pressure"
        items.append(RunningAttribute(title: meanArterialPressureKey, value: String(format: "%.1f", measurement.meanArterialPressure.value), unit: measurement.meanArterialPressure.unit.symbol))

        let heartRateKey = "Heart Rate"
        if let heartRate = measurement.pulseRate {
            items.append(RunningAttribute(title: heartRateKey, value: "\(heartRate)", unit: "BPM"))
        } else {
            items.append(RunningAttribute(title: heartRateKey, value: "N/A", unit: "BPM"))
        }
        
        return items
    }
}

private struct PressureRangeBar: View {
    
    let systolic: Double
    let diastolic: Double
    let mean: Double
    
    private var scale: ClosedRange<Double> {
        let hi = max(systolic, diastolic, mean) * 1.25
        return 0...max(hi, 1)
    }
    
    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { proxy in
                let width = proxy.size.width
                let span = scale.upperBound - scale.lowerBound
                let lo = CGFloat(diastolic / span) * width
                let hi = CGFloat(systolic / span) * width
                let mid = CGFloat(mean / span) * width
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(LinearGradient(colors: [.purple.mix(with: .white, by: 0.2), .nordicPink], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(hi - lo, 8))
                        .offset(x: min(lo, hi))
                        .shadow(color: .purple.opacity(0.6), radius: 6)
                    Circle()
                        .fill(.white)
                        .frame(width: 12, height: 12)
                        .overlay(Circle().stroke(Color.nordicGlow, lineWidth: 3))
                        .offset(x: min(max(mid - 6, 0), width - 12))
                }
            }
            .frame(height: 12)
            
            HStack {
                SilkscreenLabel(text: "DIA \(Int(diastolic))")
                Spacer()
                SilkscreenLabel(text: "MAP \(Int(mean))", tint: .nordicGlow)
                Spacer()
                SilkscreenLabel(text: "SYS \(Int(systolic))")
            }
        }
        .accessibilityHidden(true)
    }
}

private struct OceanEmptyState: View {
    
    let symbol: String
    let tint: Color
    let title: LocalizedStringKey
    let message: LocalizedStringKey?
    var code: String?
    
    var body: some View {
        VStack(spacing: 10) {
            IconTile(systemName: symbol, tint: tint, size: 52)
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
            if let message {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(Color.inkMuted)
                    .multilineTextAlignment(.center)
            }
            if let code {
                SilkscreenLabel(text: code)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }
}
