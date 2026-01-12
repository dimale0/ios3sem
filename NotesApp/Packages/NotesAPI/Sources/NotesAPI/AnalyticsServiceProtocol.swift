//
//  AnalyticsServiceProtocol.swift
//  NotesAPI
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import Foundation

public protocol AnalyticsServiceProtocol {
    func trackEvent(_ eventName: String, parameters: [String: Any]?)
    func trackScreen(_ screenName: String)
}
