//
//  FirebaseBDUIConfigService.swift
//  NotesApp
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import Foundation
import NotesAPI

#if canImport(FirebaseRemoteConfig)
import FirebaseRemoteConfig

class FirebaseBDUIConfigService: BDUIConfigServiceProtocol {
    private let remoteConfig: RemoteConfig
    
    init(remoteConfig: RemoteConfig = RemoteConfig.remoteConfig()) {
        self.remoteConfig = remoteConfig
        setupDefaults()
        setupRemoteConfigSettings()
    }
    
    private func setupRemoteConfigSettings() {
        let settings = RemoteConfigSettings()
        #if DEBUG
        settings.minimumFetchInterval = 0
        #else
        settings.minimumFetchInterval = 3600
        #endif
        remoteConfig.configSettings = settings
    }
    
    private func setupDefaults() {
        let defaults: [String: NSObject] = [
            "bd_show_search": true as NSObject,
            "bd_max_notes_count": 1000 as NSObject,
            "bd_show_creation_date": true as NSObject,
            "bd_primary_color": "#007AFF" as NSString
        ]
        remoteConfig.setDefaults(defaults)
    }
    
    func getConfig() async throws -> BDUIConfig {
        try await withCheckedThrowingContinuation { continuation in
            remoteConfig.fetch { [weak self] status, error in
                guard let self = self else {
                    continuation.resume(throwing: NSError(domain: "BDUIConfig", code: -1, userInfo: [NSLocalizedDescriptionKey: "Service deallocated"]))
                    return
                }
                
                if let error = error {
                    #if DEBUG
                    print("⚠️ Remote Config fetch error: \(error.localizedDescription)")
                    #endif
                    continuation.resume(throwing: error)
                    return
                }
                
                if status == .success {
                    self.remoteConfig.activate { [weak self] changed, error in
                        guard let self = self else { return }
                        
                        #if DEBUG
                        if changed {
                            print("✅ Remote Config: New values activated")
                        } else {
                            print("ℹ️ Remote Config: No new values to activate")
                        }
                        #endif
                        
                        let config = BDUIConfig(
                            showSearch: self.remoteConfig.configValue(forKey: "bd_show_search").boolValue,
                            maxNotesCount: Int(self.remoteConfig.configValue(forKey: "bd_max_notes_count").numberValue ?? 1000),
                            showCreationDate: self.remoteConfig.configValue(forKey: "bd_show_creation_date").boolValue,
                            primaryColor: self.remoteConfig.configValue(forKey: "bd_primary_color").stringValue
                        )
                        
                        #if DEBUG
                        print("📋 Remote Config loaded:")
                        print("   - showSearch: \(config.showSearch)")
                        print("   - showCreationDate: \(config.showCreationDate)")
                        print("   - primaryColor: \(config.primaryColor ?? "nil")")
                        #endif
                        
                        continuation.resume(returning: config)
                    }
                } else {
                    let config = BDUIConfig(
                        showSearch: self.remoteConfig.configValue(forKey: "bd_show_search").boolValue,
                        maxNotesCount: Int(self.remoteConfig.configValue(forKey: "bd_max_notes_count").numberValue ?? 1000),
                        showCreationDate: self.remoteConfig.configValue(forKey: "bd_show_creation_date").boolValue,
                        primaryColor: self.remoteConfig.configValue(forKey: "bd_primary_color").stringValue
                    )
                    
                    #if DEBUG
                    print("⚠️ Remote Config fetch status: \(status.rawValue), using cached/default values")
                    #endif
                    
                    continuation.resume(returning: config)
                }
            }
        }
    }
}
#else
class FirebaseBDUIConfigService: BDUIConfigServiceProtocol {
    init() {}
    
    func getConfig() async throws -> BDUIConfig {
        return BDUIConfig(
            showSearch: true,
            maxNotesCount: 1000,
            showCreationDate: true,
            primaryColor: "#007AFF"
        )
    }
}
#endif
