//
//  LogsPreviewScreen.swift
//  nRF Toolbox
//
//  Created by Sylwester Zielinski on 13/01/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftData
import SwiftUI
import iOS_Common_Libraries

struct LogsPreviewScreen: View {
    
    @Environment(LogsSettingsViewModel.self) var viewModel: LogsSettingsViewModel
    
    @FocusState private var isFocused: Bool
    
    @State private var followLatest = true
    @State private var scrollPosition = ScrollPosition(edge: .bottom)
    @State private var pendingOlderPageAnchorID: LogItemDomain.ID?
    
    var body: some View {
        @Bindable var viewModel = viewModel
        VStack {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(Color.inkMuted)
                    
                    TextField("Search logs", text: $viewModel.searchText, prompt: Text("Search logs..."))
                        .focused($isFocused)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    
                    if !viewModel.searchText.isEmpty {
                        Button {
                            viewModel.searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(Color.inkFaint)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .foregroundStyle(.white)
                .background {
                    Capsule(style: .continuous)
                        .fill(Color.glassFill)
                        .overlay(Capsule(style: .continuous).strokeBorder(Color.glassStroke, lineWidth: 0.75))
                }
                
                Picker("Color", selection: $viewModel.selectedLogLevel, content: {
                    ForEach(LogLevel.allCases) { log in
                        LogLevelItem(level: log).tag(log)
                    }
                }, currentValueLabel: {
                    LogLevelItem(level: viewModel.selectedLogLevel)
                })
                .tint(viewModel.selectedLogLevel.color)
                
                Button {
                    followLatest.toggle()
                    if followLatest {
                        scrollPosition.scrollTo(edge: .bottom)
                    }
                } label: {
                    Image(systemName: "arrow.down.to.line")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(followLatest ? Color.white : Color.inkMuted)
                        .frame(width: 38, height: 38)
                        .background {
                            Circle()
                                .fill(followLatest ? Color.nordicBlue.opacity(0.5) : Color.glassFill)
                                .overlay(Circle().strokeBorder(Color.glassStroke, lineWidth: 0.75))
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Follow latest")
            }
            .padding(.horizontal)
            .padding(.vertical, 8)

            LoadingListContainer(data: viewModel.logs) { logs in
                let firstID = logs.first?.id
                let lastID = logs.last?.id
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(logs, id: \.id) { log in
                            LogItem(log: log)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 16)
                                .onAppear {
                                    guard firstID == log.id else { return }
                                    pendingOlderPageAnchorID = log.id
                                    viewModel.loadOlderPage()
                                }

                            if lastID != log.id {
                                Separator()
                            }
                        }
                    }
                    .scrollTargetLayout()
                    .glassCard()
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
                .onAppear {
                    scrollPosition.scrollTo(edge: .bottom)
                }
                .defaultScrollAnchor(.bottom)
                .scrollPosition($scrollPosition)
                .onChange(of: viewModel.logs) { _, newValue in
                    guard newValue != nil else { return }

                    switch viewModel.lastUpdateReason {
                    case .filterReset:
                        scrollPosition.scrollTo(edge: .bottom)

                    case .newDataAppended:
                        if followLatest {
                            scrollPosition.scrollTo(edge: .bottom)
                        }

                    case .olderPagePrepended:
                        if let anchorID = pendingOlderPageAnchorID {
                            pendingOlderPageAnchorID = nil
                            scrollPosition.scrollTo(id: anchorID, anchor: .top)
                        }
                    }
                }
            }
        }
        .background(OceanBackground())
    }
}

private struct LoadingListContainer<Data, Content: View>: View {
    
    let data: [Data]?
    @ViewBuilder let content: ([Data]) -> Content
    
    var body: some View {
        if let data = data {
            if data.isEmpty {
                Text("No records")
                    .foregroundStyle(Color.inkMuted)
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                content(data)
            }
        } else {
            ProgressView()
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct Separator: View {
    var body: some View {
        Rectangle()
            .fill(Color.glassStroke)
            .frame(height: 0.5)
            .padding(.leading, 16)
    }
}

private struct LogItem: View {
    
    let log: LogItemDomain
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Capsule()
                .fill(log.logLevel.color)
                .frame(width: 3)
                .shadow(color: log.logLevel.color.opacity(0.6), radius: 3)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(log.displayDate)
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundStyle(Color.inkFaint)
                    
                    Spacer()
                    
                    LogLevelItem(level: log.logLevel)
                }
                
                Text(log.value)
                    .foregroundStyle(log.logLevel.color.mix(with: .white, by: 0.25))
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
            }
        }
    }
}

private struct LogLevelItem: View {
    
    let level: LogLevel
    
    var body: some View {
        Text(level.name.uppercased())
            .foregroundStyle(level.color.mix(with: .white, by: 0.35))
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .tracking(0.6)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background {
                Capsule(style: .continuous)
                    .fill(level.color.opacity(0.2))
                    .overlay(Capsule(style: .continuous).strokeBorder(level.color.opacity(0.45), lineWidth: 0.75))
            }
    }
}
