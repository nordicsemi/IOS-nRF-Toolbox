//
//  CrashRows.swift
//  nRF-Toolbox
//
//  Created by Sylwester Zielinski on 26/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI

struct ReportRow: View {
    
    let title: String
    let date: Date?
    let release: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.body.weight(.medium))
                .lineLimit(2)
            
            HStack(spacing: 6) {
                if let date {
                    Text(date.formatted(.relative(presentation: .named)))
                        .font(.caption)
                        .foregroundStyle(Color.inkMuted)
                }
                if let release {
                    VersionChip(text: "v\(release)")
                }
            }
        }
    }
}

struct CrashRow: View {
    
    let crash: NRFCloudCrash
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                GlyphTile(appearance: .crashes, size: 40)
                
                ReportRow(title: crash.title ?? crash.reason ?? "Crash",
                          date: crash.capturedDate, release: crash.release)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.inkFaint)
            }
            .padding(.vertical, 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
