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
                        .foregroundStyle(Color.white.opacity(0.18))
                        .offset(x: -14, y: -6)
                    Image(systemName: "bubble.right.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(LinearGradient(colors: [Color.nordicGlow, Color.nordicBlue], startPoint: .top, endPoint: .bottom))
                        .shadow(color: Color.nordicBlue.opacity(0.5), radius: 8)
                        .offset(x: 14, y: 8)
                }
                .frame(height: 56)
                
                Text("No messages yet")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text("Messages you send and receive will appear here.")
                    .font(.footnote)
                    .foregroundStyle(Color.inkMuted)
                    .multilineTextAlignment(.center)
                SilkscreenLabel(text: "RX 0x0003 · TX 0x0002")
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .listRowSeparator(.hidden)
        }
    }
}
