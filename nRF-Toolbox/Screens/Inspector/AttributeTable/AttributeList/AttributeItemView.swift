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
        HStack(spacing: 10) {
            paddingIndicators(attribute.level)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(attribute.name)
                    .font(attribute.level <= 1 ? .body.weight(.semibold) : .subheadline.weight(.medium))
                    .foregroundStyle(.white)
                
                Text(attribute.uuidString)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(Color.inkFaint)
                    .textSelection(.enabled)
            }
        }
        .padding(.vertical, 2)
    }
    
    @ViewBuilder
    private func paddingIndicators(_ count: UInt) -> some View {
        HStack(spacing: 5) {
            ForEach(0..<count, id: \.self) { i in
                VStack(spacing: 2) {
                    Circle()
                        .strokeBorder(Color.nordicGlow.opacity(0.8 - Double(i) * 0.2), lineWidth: 1.25)
                        .frame(width: 6, height: 6)
                    Capsule()
                        .fill(Color.nordicGlow.opacity(0.7 - Double(i) * 0.2))
                        .frame(width: 1.5, height: 22)
                }
            }
        }
    }
}
