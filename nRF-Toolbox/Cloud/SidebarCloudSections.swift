//
//  SidebarCloudSections.swift
//  nRF-Toolbox
//
//  Created by Sylwester Zielinski on 28/10/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import SwiftUI
import iOS_Common_Libraries

struct NRFCloudSection: View {
    
    @Environment(NordicAccountViewModel.self) private var account
    @Environment(NRFCloudViewModel.self) private var cloud
    
    @Binding var showProjectSheet: Bool
    
    var body: some View {
        Section("nRF Cloud (experimental)") {
            if let userName = account.userName {
                CloudAccountRow(userName: userName) {
                    account.signOut()
                    cloud.didSignOut()
                }
                
                CloudProjectRow(project: cloud.selection?.project, organization: organizationName, isLoading: cloud.isLoading) {
                    showProjectSheet = true
                }
            } else {
                CloudSignInCard(isSigningIn: account.isSigningIn) {
                    Task {
                        await account.signIn()
                        await cloud.didSignIn()
                    }
                }
            }
        }
        .animation(.snappy, value: account.userName)
    }
    
    private var organizationName: String? {
        guard let slug = cloud.selection?.organization else { return nil }
        return cloud.organizations.first { $0.slug == slug }?.name ?? slug
    }
}
