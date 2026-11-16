//
//  UARTView.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 14/4/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - UARTView

struct UARTView: View {
    
    // MARK: EnvironmentObject
    
    @Environment(UARTViewModel.self) private var viewModel: UARTViewModel
    
    // MARK: view
    
    var body: some View {
        UARTMessagesPreview(viewModel.messages.suffix(4))
        
        UARTSendMessageView()
            .fixedListRowSeparatorPadding()
        
        NavigationLink {
            UARTMessagesList()
                .environment(viewModel)
        } label: {
            LabeledContent {
                Text("\(viewModel.messages.count)")
                    .font(.body.monospaced().weight(.semibold))
                    .foregroundStyle(Color.inkMuted)
                    .contentTransition(.numericText(value: Double(viewModel.messages.count)))
            } label: {
                TileLabel(title: "All Messages", systemImage: "bubble.left.and.text.bubble.right.fill", tint: .nordicBlue)
            }
        }
    }
}
