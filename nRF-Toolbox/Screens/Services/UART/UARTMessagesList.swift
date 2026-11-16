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
                    ForEach(viewModel.messages, id: \.timestamp) { message in
                        UARTMessageView(message)
                            .listRowSeparator(.hidden)
                    }
                    
                    Color.clear
                        .frame(height: 1)
                        .listRowSeparator(.hidden)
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
            
            VStack(alignment: .leading, spacing: 12) {
                UARTPresetsMainView()
                
                UARTSendMessageView()
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 12)
            .background(.bar)
        }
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
        }
    }
}

// MARK: - Private

fileprivate extension Date {

    static let Pongo = Date(timeIntervalSince1970: 1113988039)
}

