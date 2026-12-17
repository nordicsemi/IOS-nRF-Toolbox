//
//  NordicAnalytics.swift
//  nRF Toolbox
//
//  Created by Sylwester Zielinski on 06/08/2026.
//  Copyright © 2026 Nordic Semiconductor. All rights reserved.
//

import FirebaseCore
import FirebaseAnalytics
import iOS_Common_Libraries

class NordicAnalytics {
    
    private static let isEnabledKey = "analytics.enabled"
    private static let storage = UserDefaults(suiteName: "analytics")!
    private static var hasBeenConfigured = false
    private static let log = NordicLog(category: "NordicAnalytics", subsystem: "com.nordicsemi.nrf-toolbox")
    
    static func configure() {
        guard storage.bool(forKey: isEnabledKey) else { return }
        FirebaseApp.configure()
        hasBeenConfigured = true
        logEvent(AppOpenEvent())
    }
    
    static func logEvent(_ event: AnalyticsEvent) {
        guard storage.bool(forKey: isEnabledKey) else {
            log.debug("Analytics disabled. Skipped event \(event.name) \(describe(event.parameters))")
            return
        }
        if !hasBeenConfigured {
            FirebaseApp.configure()
            hasBeenConfigured = true
        }
        Analytics.logEvent(event.name, parameters: event.parameters)
        log.info("Logged event \(event.name) \(describe(event.parameters))")
    }
    
    private static func describe(_ parameters: [String: Any]) -> String {
        parameters.isEmpty ? "" : parameters.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }.joined(separator: ", ")
    }
    
    static func setAnalyticsEnabled(_ enabled: Bool) {
        Analytics.setAnalyticsCollectionEnabled(enabled)
        storage.set(enabled, forKey: isEnabledKey)
    }
    
    static func isAnalyticsEnabled() -> Bool {
        return storage.bool(forKey: isEnabledKey)
    }
    
    static func needsPermission() -> Bool {
        return storage.object(forKey: isEnabledKey) == nil
    }
}
