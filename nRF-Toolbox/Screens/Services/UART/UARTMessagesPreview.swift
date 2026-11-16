//
//  UARTMessagesPreview.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 6/5/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

// MARK: - UARTMessagesPreview

struct UARTMessagesPreview: View {
    
    // MARK: EnvironmentObject
    
    @Environment(UARTViewModel.self) private var viewModel: UARTViewModel
    
    // MARK: Properties
    
    private let messages: [UARTMessage]
    
    // MARK: init
    
    init(_ messages: [UARTMessage]) {
        var modified = messages
        if let firstItem = messages.first {
            modified[0] = UARTMessage(text: firstItem.text, source: firstItem.source,
                                      previousMessage: nil)
        }
        self.messages = modified
    }
    
    // MARK: view
    
    var body: some View {
        ForEach(messages, id: \.timestamp) { message in
            UARTMessageView(message)
                .listRowSeparator(.hidden)
        }
        
        if viewModel.messages.isEmpty {
            VStack(spacing: 10) {
                ZStack {
                    Image(systemName: "bubble.left.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(Color(uiColor: .systemGray4))
                        .offset(x: -14, y: -6)
                    Image(systemName: "bubble.right.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(Color.accentColor.gradient)
                        .offset(x: 14, y: 8)
                }
                .frame(height: 56)
                
                Text("No messages yet")
                    .font(.subheadline.weight(.semibold))
                Text("Messages you send and receive will appear here.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .listRowSeparator(.hidden)
        }
    }
}
