//
//  UARTMessagesList.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 14/4/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - UARTMessagesList

struct UARTMessagesList: View {
    
    // MARK: EnvironmentObject
    
    @Environment(UARTViewModel.self) private var viewModel: UARTViewModel
    
    // MARK: view
    
    var body: some View {
        @Bindable var bindableVM = viewModel
        ScrollViewReader { proxy in
            List {
                Section {
                    if viewModel.messages.isEmpty {
                        VStack(spacing: 8) {
                            ChipGlyph(image: Image(systemName: "text.bubble.fill"), tint: .nordicBlue, size: 56)
                            Text("No messages yet")
                                .font(.headline)
                                .foregroundStyle(.white)
                            SilkscreenLabel(text: "Nordic UART Service · NUS")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                    
                    ForEach(viewModel.messages, id: \.timestamp) { message in
                        UARTMessageView(message)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                    }
                    
                    Color.clear
                        .frame(height: 1)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .id(Date.Pongo)
                        .onChange(of: viewModel.messages.count, initial: false) { _, _  in
                            withAnimation {
                                proxy.scrollTo(Date.Pongo, anchor: .bottom)
                            }
                        }
                }
            }
            .listStyle(.plain)
            .listRowSpacing(0.0)
            .oceanScreen()
            
            VStack(alignment: .leading, spacing: 12) {
                UARTPresetsMainView()
                
                UARTSendMessageView()
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 12)
            .background {
                UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
                    .fill(Color.glassFillStrong)
                    .overlay {
                        UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
                            .strokeBorder(Color.glassStroke, lineWidth: 0.75)
                    }
                    .ignoresSafeArea(edges: .bottom)
            }
        }
        .background(OceanBackground(showsTraces: false))
        .navigationTitle("UART Messages")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { @MainActor in
                        viewModel.clearReceivedMessages()
                    }
                } label: {
                    Image(systemName: "eraser.line.dashed")
                }
            }
        }
        .sheet(isPresented: $bindableVM.showEditPresetsSheet) {
            NavigationStack {
                UARTEditPresetsView()
                    .navigationDestination(isPresented: $bindableVM.showEditPresetSheet) {
                        UARTEditPresetView(viewModel.editedPresets.commands[viewModel.editCommandIndex])
                    }
                    .environment(viewModel)
            }
            .oceanSheet()
        }
    }
}

// MARK: - Private

fileprivate extension Date {

    static let Pongo = Date(timeIntervalSince1970: 1113988039)
}

