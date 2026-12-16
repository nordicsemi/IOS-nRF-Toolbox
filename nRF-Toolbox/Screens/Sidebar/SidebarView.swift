//
//  SidebarView.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 14/11/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries
import SwiftData

// MARK: - SidebarView

struct SidebarView: View {
    
    // MARK: Environment
    
    @Environment(RootNavigationViewModel.self) var rootViewModel: RootNavigationViewModel
    @Environment(ConnectedDevicesViewModel.self) var viewModel: ConnectedDevicesViewModel
    // @Environment(NordicAccountViewModel.self) var account: NordicAccountViewModel
    // @Environment(NRFCloudViewModel.self) var cloud: NRFCloudViewModel
    
    @Environment(\.isSplashShowing) private var isSplashShowing
    
    @State private var showFirebasePermissionDialog = false
    @State private var didCheckFirebasePermission = false
    @State private var showFirebaseSettingsDialog = false
    // @State private var showCloudProjectSheet = false
    
    // MARK: view
    
    var body: some View {
        @Bindable var bindableVM = rootViewModel
        List(selection: $bindableVM.selectedCategory) {
            Group {
            Section {
                SidebarHeroView(connectedCount: viewModel.connectedDevices.count,
                                appearances: viewModel.connectedDevices.map { ServiceAppearance(services: $0.services) }) {
                    rootViewModel.selectedCategory = .scanner
                }
            }
            
            if !viewModel.connectedDevices.isEmpty {
                Section("Connected") {
                    ForEach(Array(viewModel.connectedDevices.enumerated()), id: \.element.id) { index, device in
                        SidebarDeviceView(device)
                            .tag(RootNavigationView.MenuCategory.device(device))
                            .accessibilityIdentifier("device_item_\(index)")
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                if case .error = device.status {
                                    Button(role: .destructive) {
                                        if rootViewModel.selectedCategory == .device(device) {
                                            rootViewModel.selectedCategory = nil
                                        }
                                        viewModel.clearViewModel(device)
                                    } label: {
                                        Label("Remove", systemImage: "trash")
                                    }
                                    .accessibilityIdentifier("remove_device_\(index)")
                                }
                            }
                    }
                }
            }
            
            // NRFCloudSection(showProjectSheet: $showCloudProjectSheet)
            
            Section {
                Button {
                    rootViewModel.showAboutView = true
                } label: {
                    TileLabel(title: "About nRF Toolbox", systemImage: "app.gift.fill", tint: .nordicLake)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                
                LinkView(
                    link: .github,
                    title: "Source Code (GitHub)",
                    systemImage: "chevron.left.forwardslash.chevron.right",
                    tint: .nordicMiddleGrey,
                    url: "https://github.com/NordicSemiconductor/IOS-nRF-Toolbox"
                )
                
                LinkView(
                    link: .devZone,
                    title: "Help (Nordic DevZone)",
                    systemImage: "lifepreserver.fill",
                    tint: .nordicFall,
                    url: "https://devzone.nordicsemi.com/"
                )
                
                TileLabel(title: "Logs settings", systemImage: "gearshape.fill", tint: .nordicMiddleGrey)
                    .tag(RootNavigationView.MenuCategory.logs(LogsTab.settings))
            } header: {
                Text("More")
            } footer: {
                Text(Constant.copyright)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 12)
            }
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanScreen()
        .animation(.snappy, value: viewModel.connectedDevices.map(\.id))
        .onChange(of: rootViewModel.selectedCategory) { oldValue, newValue in
            if case .logs(.settings) = newValue, oldValue != newValue {
                NordicAnalytics.logEvent(LinkOpenEvent(link: .logger))
            }
        }
        // .alert("Sign in failed", isPresented: Binding(
            // get: { account.errorMessage != nil },
            // set: { if !$0 { account.errorMessage = nil } }
        // )) {
            // Button("OK", role: .cancel) {}
        // } message: {
            // Text(account.errorMessage ?? "")
        // }
        // .onChange(of: account.isSigningIn) { wasSigningIn, isSigningIn in
            // if wasSigningIn, !isSigningIn, account.isSignedIn, cloud.selection == nil {
                // showCloudProjectSheet = true
            // }
        // }
        // .sheet(isPresented: $showCloudProjectSheet) {
            // NavigationStack {
                // NRFCloudProjectSheet()
            // }
            // .oceanSheet()
        // }
        .task(id: isSplashShowing) {
            guard !isSplashShowing, !didCheckFirebasePermission else { return }
            didCheckFirebasePermission = true
            showFirebasePermissionDialog = NordicAnalytics.needsPermission()
        }
        .sheet(isPresented: $showFirebasePermissionDialog) {
            NavigationStack {
                AnalyticsPermissionRequestDialog()
            }
            .oceanSheet()
        }
        .sheet(isPresented: $showFirebaseSettingsDialog) {
            NavigationStack {
                AnalyticsPermissionSwitchDialog()
            }
            .oceanSheet()
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showFirebaseSettingsDialog = true
                } label: {
                    Image(systemName: "chart.bar.xaxis")
                }
                .accessibilityLabel("Analytics")
            }
        }
    }
}
