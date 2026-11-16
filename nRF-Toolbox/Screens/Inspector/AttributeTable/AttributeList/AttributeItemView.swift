//
//  AttributeItemView.swift
//  nRF-Toolbox
//
//  Created by Nick Kibysh on 23/10/2023.
//  Copyright © 2023 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Bluetooth_Numbers_Database

// MARK: - AttributeItemView

struct AttributeItemView: View {
    
    // MARK: Private Properties
    
    private let attribute: Attribute
    
    // MARK: init
    
    init(_ attribute: Attribute) {
        self.attribute = attribute
    }
    
    // MARK: view
    
    var body: some View {
        HStack {
            paddingIndicators(attribute.level)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(attribute.name)
                    .font(.body.weight(.medium))
                
                Text(attribute.uuidString)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
            .padding(.leading, 4)
        }
    }
    
    @ViewBuilder
    private func paddingIndicators(_ count: UInt) -> some View {
        HStack(spacing: 4) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(Color.accentColor.opacity(0.9 - Double(i) * 0.25))
                    .frame(width: 4, height: 28)
            }
        }
    }
}
