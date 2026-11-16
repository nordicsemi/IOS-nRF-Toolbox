//
//  NRFCloudProjectSheet.swift
//  nRF-Toolbox
//
//  Created by Sylwester Zielinski on 26/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

struct NRFCloudProjectSheet: View {
    
    @Environment(NRFCloudViewModel.self) private var cloud
    @Environment(\.dismiss) private var dismiss
    
    @State private var organization = ""
    @State private var project = ""
    
    private var organizationName: String? {
        cloud.organizations.first { $0.slug == organization }?.name
    }
    
    var body: some View {
        List {
            Group {
                header
                organizationSection
                projectsSection
                errorSection
            }
            .glassRows()
        }
        .listStyle(.insetGrouped)
        .oceanScreen()
        .presentationBackground {
            OceanBackground(showsTraces: false)
        }
        .presentationCornerRadius(34)
        .sensoryFeedback(.selection, trigger: project)
        .navigationTitle("nRF Cloud")
        .navigationBarTitleDisplayMode(.inline)
        .presentationDragIndicator(.visible)
        .task {
            organization = cloud.selection?.organization ?? ""
            project = cloud.selection?.project ?? ""
            if cloud.organizations.isEmpty {
                await cloud.loadOrganizations()
            }
            if organization.isEmpty {
                organization = cloud.organizations.first?.slug ?? ""
            }
        }
        .onChange(of: cloud.organizations) { _, organizations in
            if organization.isEmpty {
                organization = organizations.first?.slug ?? ""
            }
        }
        .onChange(of: cloud.selection) { _, selection in
            if selection != nil { dismiss() }
        }
        .onChange(of: organization) { _, newValue in
            guard !newValue.isEmpty else { return }
            if newValue != cloud.selection?.organization {
                project = ""
            }
            guard newValue != cloud.selection?.organization || cloud.projects.isEmpty else { return }
            Task { await cloud.loadProjects(organization: newValue) }
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    cloud.selectProject(organization: organization, project: project)
                    dismiss()
                }
                .disabled(organization.isEmpty || project.isEmpty)
            }
        }
    }
    
    private var header: some View {
        Section {
            CloudHeroHeader(
                title: "Choose a project",
                message: "Crashes and reboots of your devices are loaded from the selected nRF Cloud project.",
                symbol: "cloud.fill",
                colors: [.nordicLake, .nordicBlue, .indigo.mix(with: .nordicLake, by: 0.5)]
            )
        }
    }
    
    private var organizationSection: some View {
        Section("Organization") {
            Menu {
                Picker("Organization", selection: $organization) {
                    ForEach(cloud.organizations) { item in
                        Text(item.name).tag(item.slug)
                    }
                }
            } label: {
                HStack {
                    Label {
                        Text(organizationName ?? (cloud.isLoadingProjects ? "Loading…" : "No organization"))
                            .font(.body.weight(.medium))
                            .foregroundStyle(organizationName == nil ? Color.inkMuted : Color.white)
                    } icon: {
                        GlyphTile(appearance: ServiceAppearance(symbol: "building.2.fill", color: .nordicBlueslate), size: 40)
                    }
                    
                    Spacer()
                    
                    if cloud.organizations.count > 1 {
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.inkMuted)
                    }
                }
                .contentShape(Rectangle())
            }
            .disabled(cloud.organizations.count < 2)
        }
    }
    
    private var projectsSection: some View {
        Section("Projects") {
            if cloud.isLoadingProjects && cloud.projects.isEmpty {
                CloudLoadingRow(text: "Loading projects…")
            } else if cloud.projects.isEmpty && cloud.projectsErrorMessage == nil {
                VStack(spacing: 8) {
                    Image(systemName: "tray.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(Color.inkFaint)
                    Text("No projects in this organization")
                        .font(.subheadline)
                        .foregroundStyle(Color.inkMuted)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            } else {
                ForEach(cloud.projects) { item in
                    projectRow(item)
                }
            }
        }
    }
    
    @ViewBuilder
    private var errorSection: some View {
        if let message = cloud.projectsErrorMessage {
            Section {
                CloudErrorRow(message: message)
                
                CloudSecondaryButton(title: "Try Again", systemImage: "arrow.clockwise") {
                    Task { await cloud.loadOrganizations() }
                }
            }
        }
    }
    
    private func projectRow(_ item: NRFCloudProject) -> some View {
        let isSelected = item.slug == project
        return Button {
            project = item.slug
        } label: {
            ProjectRowView(name: item.name, slug: item.slug, isSelected: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
