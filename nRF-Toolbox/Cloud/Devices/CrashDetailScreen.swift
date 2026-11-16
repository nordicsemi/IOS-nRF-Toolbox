//
//  CrashDetailScreen.swift
//  nRF-Toolbox
//
//  Created by Sylwester Zielinski on 26/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

struct CrashDetailScreen: View {

    @Environment(NRFCloudViewModel.self) private var cloud
    @Environment(\.dismiss) private var dismiss

    let crash: NRFCloudCrash

    @State private var detail: NRFCloudCrashDetail?
    @State private var errorMessage: String?
    @State private var selectedThreadID: Int?

    var body: some View {
        List {
            Group {
                Section {
                    CrashHero(crash: crash, detail: detail)
                }

                if let detail {
                    CrashDetailSections(detail: detail, selectedThreadID: $selectedThreadID)
                } else if let errorMessage {
                    Section {
                        CloudErrorRow(message: errorMessage)

                        CloudSecondaryButton(title: "Retry", systemImage: "arrow.clockwise") {
                            Task { await load() }
                        }
                    }
                } else {
                    Section {
                        CloudLoadingRow(text: "Loading crash details…")
                    }
                }
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanScreen()
        .presentationBackground {
            OceanBackground(showsTraces: false)
        }
        .presentationCornerRadius(34)
        .animation(.smooth, value: detail)
        .navigationTitle(crash.title ?? crash.reason ?? "Crash")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Label("Close", systemImage: "xmark")
                        .labelStyle(.iconOnly)
                }
            }

            if let detail, let thread = detail.thread(id: selectedThreadID) {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: report(detail, thread: thread))
                }
            }
        }
        .task {
            await load()
        }
    }

    private func report(_ detail: NRFCloudCrashDetail, thread: NRFCloudCrashDetail.Thread) -> String {
        var lines = [detail.title ?? detail.reason ?? "Crash"]
        if let date = detail.capturedDate {
            lines.append("Captured: \(date.formatted(date: .abbreviated, time: .standard))")
        }
        if let release = detail.release {
            lines.append("Software version: \(release)")
        }
        lines.append("Thread: \(thread.label)")
        for (offset, frame) in thread.frames.enumerated() {
            let location = frame.location.map { " (\($0))" } ?? ""
            lines.append("#\(frame.index ?? offset) \(frame.function ?? "?")\(location) \(frame.address ?? "")")
        }
        return lines.joined(separator: "\n")
    }

    private func load() async {
        errorMessage = nil
        do {
            detail = try await cloud.crashDetail(for: crash)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

extension NRFCloudCrashDetail {

    func thread(id: Int?) -> Thread? {
        threads.first(where: { $0.id == id }) ?? defaultThread
    }
}

extension NRFCloudCrashDetail.Thread {

    var label: String {
        var label = displayName
        if isCrashed {
            label += " (crashed)"
        } else if isCurrent {
            label += " (current)"
        }
        return label
    }
}

struct CrashHero: View {

    let crash: NRFCloudCrash
    let detail: NRFCloudCrashDetail?

    private var chips: [String] {
        var chips: [String] = []
        if let release = detail?.release ?? crash.release {
            chips.append("v\(release)")
        }
        if let os = detail?.operatingSystem {
            chips.append(os)
        }
        if let date = detail?.capturedDate ?? crash.capturedDate {
            chips.append(date.formatted(date: .abbreviated, time: .shortened))
        }
        return chips
    }

    private var message: String {
        let reason = detail?.reason ?? crash.reason
        let date = detail?.capturedDate ?? crash.capturedDate
        let when = date.map { "Captured \($0.formatted(.relative(presentation: .named)))" }
        return [reason, when].compactMap { $0 }.joined(separator: " · ")
    }

    var body: some View {
        CloudHeroHeader(
            title: detail?.title ?? crash.title ?? crash.reason ?? "Crash",
            message: message,
            symbol: "exclamationmark.octagon.fill",
            colors: [.nordicRed, .nordicPink.mix(with: .nordicRed, by: 0.4), .nordicFall],
            chips: chips
        )
    }
}

struct CrashDetailSections: View {

    let detail: NRFCloudCrashDetail
    @Binding var selectedThreadID: Int?

    var body: some View {
        summary
        stackTrace
        registers
        logs
        coredump
    }

    @ViewBuilder
    private var summary: some View {
        Section("Summary") {
            row("Reason", detail.reason, systemImage: "exclamationmark.bubble.fill", tint: .nordicRed)
            row("Captured", detail.capturedDate?.formatted(date: .abbreviated, time: .standard), systemImage: "clock.fill", tint: .nordicMiddleGrey)
            row("Software version", detail.release, systemImage: "shippingbox.fill", tint: .indigo)
            row("Operating system", detail.operatingSystem, systemImage: "cpu.fill", tint: .nordicLake)
            if let message = detail.message, !message.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    TileLabel(title: "Message", systemImage: "text.quote", tint: .nordicFall)
                    Text(message)
                        .font(.callout.monospaced())
                        .foregroundStyle(Color.inkMuted)
                        .textSelection(.enabled)
                        .padding(.leading, 42)
                }
            }
        }
    }

    @ViewBuilder
    private var stackTrace: some View {
        if let thread = detail.thread(id: selectedThreadID) {
            Section {
                if detail.threads.count > 1 {
                    Picker(selection: Binding(
                        get: { thread.id },
                        set: { selectedThreadID = $0 }
                    )) {
                        ForEach(detail.threads) { thread in
                            Text(thread.label).tag(thread.id)
                        }
                    } label: {
                        TileLabel(title: "Thread", systemImage: "point.3.connected.trianglepath.dotted", tint: .indigo)
                    }
                }

                if let state = thread.state {
                    LabeledContent("State") {
                        StatusPill(text: LocalizedStringKey(state), tint: thread.isCrashed ? .nordicRed : .nordicLake)
                    }
                }

                if let size = thread.stackSize, let unused = thread.stackUnused, size > 0 {
                    StackUsageRow(used: size - unused, total: size)
                }

                if thread.frames.isEmpty {
                    Text("No stack trace available for this thread")
                        .foregroundStyle(Color.inkMuted)
                }

                ForEach(Array(thread.frames.enumerated()), id: \.offset) { offset, frame in
                    FrameRow(position: frame.index ?? offset, frame: frame, isTop: offset == 0, isLast: offset == thread.frames.count - 1, highlight: thread.isCrashed)
                        .listRowSeparator(.hidden)
                }
            } header: {
                Text("Stack Trace")
            }
        }
    }

    @ViewBuilder
    private var registers: some View {
        if !detail.faultRegisters.isEmpty {
            Section("Fault Registers") {
                RegisterGrid(registers: detail.faultRegisters)

                ForEach(detail.faultNotes, id: \.self) { note in
                    Label(note, systemImage: "info.circle.fill")
                        .font(.caption)
                        .foregroundStyle(Color.inkMuted)
                }
            }
        }

        if let thread = detail.thread(id: selectedThreadID), !thread.registers.isEmpty {
            Section {
                DisclosureGroup {
                    RegisterGrid(registers: thread.registers)
                } label: {
                    TileLabel(title: LocalizedStringKey("\(thread.displayName) registers"), systemImage: "memorychip.fill", tint: .nordicLake)
                }
            }
        }
    }

    @ViewBuilder
    private var logs: some View {
        if !detail.logs.isEmpty {
            Section {
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(detail.logs.enumerated()), id: \.offset) { _, line in
                            HStack(alignment: .top, spacing: 8) {
                                Capsule()
                                    .fill(color(for: line.level))
                                    .frame(width: 3)
                                Text(line.text)
                                    .font(.caption.monospaced())
                                    .foregroundStyle(line.level == nil ? Color.inkMuted : color(for: line.level))
                                    .textSelection(.enabled)
                            }
                        }
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                } label: {
                    TileLabel(title: LocalizedStringKey("Device log (\(detail.logs.count) lines)"), systemImage: "doc.plaintext.fill", tint: .nordicMiddleGrey)
                }
            }
        }
    }

    @ViewBuilder
    private var coredump: some View {
        if detail.coredumpStatus != nil || detail.buildID != nil {
            Section("Coredump") {
                row("Status", detail.coredumpStatus, systemImage: "externaldrive.fill", tint: .nordicLake)
                if let buildID = detail.buildID {
                    VStack(alignment: .leading, spacing: 6) {
                        TileLabel(title: "Build ID", systemImage: "number", tint: .indigo)

                        Text(buildID)
                            .font(.caption.monospaced())
                            .foregroundStyle(Color.inkMuted)
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .textSelection(.enabled)
                            .padding(.leading, 42)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func row(_ title: String, _ value: String?, systemImage: String, tint: Color) -> some View {
        if let value {
            LabeledContent {
                Text(value)
                    .multilineTextAlignment(.trailing)
            } label: {
                TileLabel(title: LocalizedStringKey(title), systemImage: systemImage, tint: tint)
            }
        }
    }

    private func color(for level: String?) -> Color {
        switch level?.uppercased() {
        case "ERROR": Color.nordicRed
        case "WARNING": Color.nordicFall
        default: Color.inkFaint
        }
    }
}

private struct StackUsageRow: View {

    let used: Int
    let total: Int

    private var fraction: Double { Double(used) / Double(total) }

    private var tint: Color {
        switch fraction {
        case ..<0.6: .green
        case ..<0.85: .orange
        default: .nordicRed
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Stack used")
                Spacer()
                Text("\(used) of \(total) bytes")
                    .font(.callout.monospaced())
                    .foregroundStyle(Color.inkMuted)
            }
            ProgressView(value: fraction)
                .tint(tint)
        }
        .padding(.vertical, 2)
    }
}

private struct FrameRow: View {

    let position: Int
    let frame: NRFCloudCrashDetail.Frame
    let isTop: Bool
    let isLast: Bool
    let highlight: Bool

    private var tint: Color { isTop && highlight ? .nordicRed : .nordicMiddleGrey }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                Text("\(position)")
                    .font(.caption2.monospaced().weight(.bold))
                    .foregroundStyle(isTop && highlight ? .white : tint)
                    .frame(width: 26, height: 26)
                    .background {
                        Circle()
                            .fill(isTop && highlight ? AnyShapeStyle(tint.gradient) : AnyShapeStyle(tint.opacity(0.14)))
                    }
                if !isLast {
                    Rectangle()
                        .fill(Color.glassStroke)
                        .frame(width: 1.5)
                        .frame(maxHeight: .infinity)
                        .padding(.vertical, 2)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(frame.function ?? "unknown")
                    .font(.callout.monospaced().weight(isTop ? .semibold : .regular))
                    .foregroundStyle(isTop && highlight ? Color.nordicRed.mix(with: .white, by: 0.2) : .white)
                    .textSelection(.enabled)

                HStack(spacing: 8) {
                    if let location = frame.location {
                        Label(location, systemImage: "doc")
                            .labelStyle(TintedIconLabelStyle(tint: Color.inkMuted))
                    }

                    Spacer(minLength: 0)

                    if let address = frame.address {
                        Text(address)
                            .foregroundStyle(Color.inkFaint)
                    }
                }
                .font(.caption.monospaced())
                .foregroundStyle(Color.inkMuted)
            }
            .padding(.bottom, isLast ? 0 : 10)
        }
        .listRowInsets(EdgeInsets(top: isTop ? 12 : 0, leading: 16, bottom: isLast ? 12 : 0, trailing: 16))
    }
}

private struct RegisterGrid: View {

    let registers: [NRFCloudCrashDetail.Register]

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
            ForEach(Array(registers.enumerated()), id: \.offset) { _, register in
                VStack(alignment: .leading, spacing: 2) {
                    Text(register.name)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.inkMuted)
                    Text(register.value)
                        .font(.footnote.monospaced())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .padding(.vertical, 4)
    }
}
