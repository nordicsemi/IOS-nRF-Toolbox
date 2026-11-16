//
//  UARTMessageView.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 14/4/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

// MARK: - UARTMessageView

struct UARTMessageView: View {
    
    // MARK: Private Properties
    
    private static let dateFormatter: DateFormatter = {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US")
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
        dateFormatter.doesRelativeDateFormatting = true
        return dateFormatter
    }()
    
    private let message: UARTMessage
    
    // MARK: init
    
    init(_ message: UARTMessage) {
        self.message = message
    }
    
    @ViewBuilder
    private var timestamp: some View {
        if message.showTimestamp {
            HStack(spacing: 6) {
                SilkscreenLabel(text: message.source == .user ? "TX" : "RX", tint: message.source == .user ? .nordicGlow : .nordicSand)
                Text(Self.dateFormatter.string(from: message.timestamp))
                    .font(.caption2)
                    .foregroundStyle(Color.inkFaint)
            }
            .padding(.horizontal, 6)
        }
    }
    
    // MARK: view
    
    var body: some View {
        HStack {
            if message.source == .user {
                Spacer(minLength: 48)
                
                VStack(alignment: .trailing, spacing: 4) {
                    timestamp
                    message
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    timestamp
                    message
                }
                
                Spacer(minLength: 48)
            }
        }
    }
}
