//
//  BlinkyView.swift
//  nRF Toolbox
//
//  Created by Dinesh Harjani on 5/6/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//


import SwiftUI

// MARK: - BlinkyView

struct BlinkyView: View {
    
    // MARK: Environment
    
    @Environment(BlinkyViewModel.self) private var viewModel: BlinkyViewModel
    
    // MARK: view
    
    var body: some View {
        LabeledContent {
            @Bindable var bindableVm = viewModel
            Toggle(viewModel.isLedOn ? "ON" : "OFF", isOn: $bindableVm.isLedOn)
        } label: {
            Label {
                Text("LED State")
            } icon: {
                IconTile(systemName: viewModel.isLedOn ? "lightbulb.max.fill" : "lightbulb",
                         tint: viewModel.isLedOn ? .nordicSun : .nordicMiddleGrey)
            }
        }
        
        LabeledContent {
            StatusPill(text: viewModel.isButtonPressed ? "Pressed" : "Released",
                       tint: viewModel.isButtonPressed ? .accentColor : .nordicMiddleGrey)
        } label: {
            Label {
                Text("Button State")
            } icon: {
                IconTile(systemName: viewModel.isButtonPressed ? "button.horizontal.fill" : "button.horizontal",
                         tint: viewModel.isButtonPressed ? .accentColor : .nordicMiddleGrey)
            }
        }
    }
}
