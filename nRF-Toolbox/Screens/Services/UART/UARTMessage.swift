//
//  UARTMessage.swift
//  nRF-Toolbox
//
//  Created by Dinesh Harjani on 14/4/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

// MARK: - UARTMessage

struct UARTMessage: Equatable {
    
    // MARK: Properties
    
    let text: String
    let source: Source
    let timestamp: Date
    let showTimestamp: Bool
    
    // MARK: init
    
    init(text: String, source: Source, previousMessage: Self?) {
        self.text = text
        self.source = source
        let now = Date.now
        self.timestamp = now
        if let previousMessage {
            let previousDateComponents = Calendar.current.dateComponents([.hour, .minute],from: previousMessage.timestamp)
            let nowComponents = Calendar.current.dateComponents([.hour, .minute], from: now)
            self.showTimestamp = previousDateComponents.hour != nowComponents.hour
                || previousDateComponents.minute != nowComponents.minute
        } else {
            self.showTimestamp = true
        }
    }
    
    // MARK: Private
    
    private var bubbleShape: UnevenRoundedRectangle {
        switch source {
        case .user:
            UnevenRoundedRectangle(topLeadingRadius: 18, bottomLeadingRadius: 18, bottomTrailingRadius: 5, topTrailingRadius: 18, style: .continuous)
        case .other:
            UnevenRoundedRectangle(topLeadingRadius: 18, bottomLeadingRadius: 5, bottomTrailingRadius: 18, topTrailingRadius: 18, style: .continuous)
        }
    }
}

// MARK: - View

extension UARTMessage: View {
    
    var body: some View {
        Text(text)
            .font(.body.monospaced())
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background {
                if source == .user {
                    bubbleShape
                        .fill(LinearGradient(colors: [Color.nordicBlue.mix(with: .white, by: 0.1), Color.nordicLake], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .overlay(bubbleShape.strokeBorder(.white.opacity(0.22), lineWidth: 0.75))
                        .shadow(color: Color.nordicBlue.opacity(0.4), radius: 8, y: 3)
                } else {
                    bubbleShape
                        .fill(Color.glassFillStrong)
                        .overlay(bubbleShape.strokeBorder(Color.glassStroke, lineWidth: 0.75))
                }
            }
            .textSelection(.enabled)
    }
}

// MARK: - Source

extension UARTMessage {
    
    enum Source {
        case user
        case other
    }
}
