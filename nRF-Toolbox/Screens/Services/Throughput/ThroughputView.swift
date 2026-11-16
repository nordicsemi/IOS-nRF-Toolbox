//
//  ThroughputView.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 27/1/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - ThroughputView

struct ThroughputView: View {
    
    // MARK: EnvironmentObject
    
    @Environment(ThroughputViewModel.self) private var viewModel: ThroughputViewModel
    
    // MARK: Properties
    
    static let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter
    }()
    
    enum Field {
        case mtu
        case numberInput
    }
    
    @FocusState private var focusedField: Field?
    
    // MARK: view
    
    var body: some View {
        let throughput = viewModel.readData.throughputMeasurement()
        VStack(spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(String(format: "%.2f", throughput.value))
                    .font(.system(size: 52, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .contentTransition(.numericText(value: throughput.value))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text("\(throughput.unit.symbol)/s")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.inkMuted)
            }
            
            Text(viewModel.inProgress ? "Measuring throughput" : "Throughput")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            
            ThroughputProgressBar(progress: viewModel.inProgress ? viewModel.testProgress / 100 : 0, isActive: viewModel.inProgress)
                .frame(height: 10)
                .padding(.top, 4)
            
            HStack {
                SilkscreenLabel(text: "MTU \(viewModel.mtu + 3) B")
                Spacer()
                SilkscreenLabel(text: viewModel.inProgress ? String(format: "%.0f%%", viewModel.testProgress) : "Idle", tint: viewModel.inProgress ? .nordicGlow : .inkFaint)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .animation(.smooth, value: viewModel.inProgress)
        
        NumberedColumnGrid(columns: 2, data: attributes) { item in
            RunningValuesGridItem(title: item.title, value: item.value, unit: item.unit)
        }
        .listRowSeparator(.hidden)
        
        Group {
            LabeledContent {
                Text("\(viewModel.mtu + 3)")
                    .font(.body.monospaced().weight(.semibold))
                    .foregroundStyle(Color.nordicGlow)
                    .multilineTextAlignment(.trailing)
            } label: {
                TileLabel(title: "MTU (in bytes)", systemImage: "shippingbox.fill", tint: .nordicLake)
            }
            
            @Bindable var bindableVm = viewModel
            InlinePicker(title: "Test Mode", selectedValue: $bindableVm.testMode)
            
            LabeledContent {
                TextField(viewModel.isTimeLimited ? "Time Limit here" : "Test Size here", value: viewModel.isTimeLimited ? $bindableVm.testTimeLimit.value : $bindableVm.testSize.value, formatter: Self.formatter)
                    .font(.body.monospaced().weight(.semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 125)
                    .focused($focusedField, equals: .numberInput)
                    .keyboardType(viewModel.isTimeLimited ? .numberPad : .decimalPad)
            } label: {
                TileLabel(title: viewModel.isTimeLimited ? "Time Limit (seconds)" : "Test Size (in kB)", systemImage: viewModel.isTimeLimited ? "timer" : "externaldrive.fill", tint: .nordicSand)
            }
        }
        .disabled(viewModel.inProgress)
        
        Button {
            viewModel.runTest()
        } label: {
            Label(viewModel.inProgress ? "Stop" : "Run",
                  systemImage: viewModel.inProgress ? "stop.fill" : "play.fill")
        }
        .buttonStyle(PrimaryCapsuleButtonStyle(tint: viewModel.inProgress ? .nordicRed : .nordicBlue))
        .listRowSeparator(.hidden)
    }
    
    // MARK: attributes
    
    private var attributes: [RunningAttribute] {
        var items = [RunningAttribute]()
        let speedKey = "Speed"
        items.append(RunningAttribute(title: speedKey, value: String(format: "%.2f", viewModel.readData.throughputMeasurement().value), unit: "\(viewModel.readData.throughputMeasurement().unit.symbol)/s"))
        
        let durationKey = "Duration"
        items.append(RunningAttribute(title: durationKey, value: String(format: "%.2f", viewModel.testDuration.value), unit: viewModel.testDuration.unit.symbol))
        
        let countKey = "Count"
        items.append(RunningAttribute(title: countKey, value: "\(viewModel.readData.numberOfWrites)", unit: "writes"))
        
        let dataKey = "Data"
        items.append(RunningAttribute(title: dataKey, value: String(format: "%.2f", viewModel.readData.bytesReceivedMeasurement().value), unit: viewModel.readData.bytesReceivedMeasurement().unit.symbol))
        return items
    }
}


private struct ThroughputProgressBar: View {
    
    let progress: Double
    let isActive: Bool
    
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.08))
                    .overlay(Capsule(style: .continuous).strokeBorder(Color.glassStroke, lineWidth: 0.75))
                HStack(spacing: 3) {
                    ForEach(0..<24, id: \.self) { _ in
                        Rectangle()
                            .fill(Color.white.opacity(0.06))
                            .frame(width: 1)
                        Spacer(minLength: 0)
                    }
                }
                .padding(.horizontal, 6)
                Capsule(style: .continuous)
                    .fill(LinearGradient(colors: [Color.nordicBlue, Color.nordicGlow], startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(isActive ? 10 : 0, proxy.size.width * min(max(progress, 0), 1)))
                    .shadow(color: Color.nordicGlow.opacity(0.7), radius: 6)
                    .animation(.smooth, value: progress)
            }
        }
    }
}
