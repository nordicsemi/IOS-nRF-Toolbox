//
//  CrashListScreen.swift
//  nRF-Toolbox
//
//  Created by Sylwester Zielinski on 26/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

struct CrashListScreen: View {
    
    @Environment(NRFCloudViewModel.self) private var cloud
    
    let viewModel: DeviceCrashesViewModel
    
    private var crashes: [NRFCloudCrash] {
        guard let device = viewModel.cloudDevice,
              case .loaded(let items) = cloud.crashStates[device.id] else { return [] }
        return items
    }
    
    private var paging: NRFCloudViewModel.CrashPaging? {
        guard let device = viewModel.cloudDevice else { return nil }
        return cloud.crashPaging[device.id]
    }
    
    var body: some View {
        CrashListContent(crashes: crashes, totalCount: paging?.totalCount, hasMore: paging?.hasMore ?? false,
                         isLoadingMore: paging?.isLoadingMore ?? false, loadMoreError: paging?.errorMessage,
                         isLoading: viewModel.isLoading, onLoadMore: {
            guard let device = viewModel.cloudDevice else { return }
            if paging?.isExpanded == true {
                await cloud.loadMoreCrashes(for: device)
            } else {
                await cloud.expandCrashes(for: device)
            }
        }) { crash in
            viewModel.selectedCrash = crash
        }
        .task {
            guard let device = viewModel.cloudDevice else { return }
            await cloud.expandCrashes(for: device)
        }
        .navigationTitle("Crashes")
        .navigationBarTitleDisplayMode(.large)
    }
}

struct CrashListContent: View {
    
    let crashes: [NRFCloudCrash]
    let totalCount: Int?
    let hasMore: Bool
    let isLoadingMore: Bool
    let loadMoreError: String?
    let isLoading: Bool
    let onLoadMore: () async -> Void
    let onSelect: (NRFCloudCrash) -> Void
    
    private var groups: [(day: Date?, items: [NRFCloudCrash])] {
        let calendar = Calendar.current
        var order: [Date?] = []
        var buckets: [Date?: [NRFCloudCrash]] = [:]
        for crash in crashes {
            let day = crash.capturedDate.map { calendar.startOfDay(for: $0) }
            if buckets[day] == nil { order.append(day) }
            buckets[day, default: []].append(crash)
        }
        return order.map { ($0, buckets[$0] ?? []) }
    }
    
    var body: some View {
        List {
            Group {
                Section {
                    CrashHealthRow(count: totalCount ?? crashes.count, latest: crashes.first?.capturedDate, isLoading: isLoading, onRefresh: nil)
                }
            
                ForEach(groups, id: \.day) { group in
                    Section {
                        ForEach(group.items) { crash in
                            CrashRow(crash: crash) {
                                onSelect(crash)
                            }
                        }
                    } header: {
                        Text(title(for: group.day))
                    }
                }
                
                if hasMore {
                    Section {
                        if let loadMoreError {
                            CloudErrorRow(message: loadMoreError)
                        }
                        
                        if isLoadingMore {
                            CloudLoadingRow(text: "Loading more crashes…")
                        } else {
                            CloudSecondaryButton(title: "Load More", systemImage: "arrow.down.circle.fill", tint: .nordicRed) {
                                Task { await onLoadMore() }
                            }
                        }
                    }
                }
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanScreen()
        .overlay(alignment: .top) {
            if isLoading {
                ProgressView()
                    .padding(8)
                    .background(Color.glassFillStrong, in: Capsule())
            }
        }
        .animation(.snappy, value: crashes)
    }
    
    private func title(for day: Date?) -> String {
        guard let day else { return "Unknown date" }
        let calendar = Calendar.current
        if calendar.isDateInToday(day) { return "Today" }
        if calendar.isDateInYesterday(day) { return "Yesterday" }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }
}
