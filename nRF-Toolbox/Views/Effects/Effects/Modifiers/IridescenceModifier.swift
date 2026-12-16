//
//  IridescenceModifier.swift
//  iOSCommonLibraries
//
//  Created by Dinesh Harjani on 12/3/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

// MARK: - IridescenceView

@available(iOS 17.0, macCatalyst 17.0, macOS 14.0, *)
public struct IridescenceView<Content: View>: View {
    
    // MARK: Private Properties
    
    @State private var start: Date = .now
    
    private let shaderLibrary = ShaderLibrary.bundle(.main)
    private let animationInterval: Double = 1 / 24
    private let content: () -> Content
  
    // MARK: Init
    
    init(content: @escaping () -> Content) {
        self.content = content
    }
    
    // MARK: view
    
    public var body: some View {
        TimelineView(.animation(minimumInterval: animationInterval)) { timelineView in
            let timeSince = start.distance(to: timelineView.date)
            content()
                .visualEffect { content, proxy in
                    content
                        .colorEffect(shaderLibrary.iridescence(
                            .float2(proxy.size),
                            .float(timeSince)
                        ))
                }
        }
    }
}

enum Iridescence {
    
    static func precompile() async {
        _ = try? await ShaderLibrary.bundle(.main)
            .iridescence(.float2(1, 1), .float(0))
            .compile(as: .colorEffect)
    }
}

// MARK: - ViewModifier

@available(iOS 17.0, macCatalyst 17.0, macOS 14.0, *)
public struct IridescenceModifier: ViewModifier {
  
    public func body(content: Content) -> some View {
        IridescenceView { content }
    }
}

@available(iOS 17.0, macCatalyst 17.0, macOS 14.0, *)
public extension View {
      
    func iridescence() -> some View {
        modifier(IridescenceModifier())
    }
}
