//
//  FirebaseAnalyticsService.swift
//  NotesApp
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import Foundation
import NotesAPI

#if canImport(FirebaseAnalytics)
import FirebaseAnalytics

class FirebaseAnalyticsService: AnalyticsServiceProtocol {
    init() {}
    
    func trackEvent(_ eventName: String, parameters: [String: Any]?) {
        Analytics.logEvent(eventName, parameters: parameters)
        #if DEBUG
        print("📊 Firebase Analytics: Event '\(eventName)' sent with parameters: \(parameters ?? [:])")
        #endif
    }
    
    func trackScreen(_ screenName: String) {
        Analytics.logEvent(AnalyticsEventScreenView, parameters: [
            AnalyticsParameterScreenName: screenName
        ])
    }
}
#else
class FirebaseAnalyticsService: AnalyticsServiceProtocol {
    init() {}
    
    func trackEvent(_ eventName: String, parameters: [String: Any]?) {
        #if DEBUG
        print("📊 Analytics Event: \(eventName), Parameters: \(parameters ?? [:])")
        #endif
    }
    
    func trackScreen(_ screenName: String) {
        #if DEBUG
        print("📱 Screen View: \(screenName)")
        #endif
    }
}
#endif
