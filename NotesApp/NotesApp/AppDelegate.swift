//
//  AppDelegate.swift
//  NotesApp
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import UIKit

#if canImport(FirebaseCore)
import FirebaseCore
#endif

#if canImport(FirebaseAnalytics)
import FirebaseAnalytics
#endif

#if canImport(FirebaseCrashlytics)
import FirebaseCrashlytics
#endif

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        #if canImport(FirebaseCore)
        FirebaseApp.configure()
        
        #if canImport(FirebaseAnalytics) && DEBUG
        if ProcessInfo.processInfo.arguments.contains("-FIRDebugEnabled") {
            Analytics.setAnalyticsCollectionEnabled(true)
            print("🔥 Firebase Analytics DebugView enabled")
            print("💡 Open Firebase Console → Analytics → DebugView to see events in real-time")
        } else {
            print("💡 Tip: Add '-FIRDebugEnabled' to Arguments in Scheme to enable DebugView")
        }
        #endif
        
        #if canImport(FirebaseCrashlytics)
        #if DEBUG
        print("💥 Crashlytics initialized - crashes will be sent on next app launch")
        print("💡 To test: Trigger a crash, then restart the app")
        #endif
        #endif
        
        #if DEBUG
        print("🔥 Firebase initialized (Debug mode)")
        #else
        print("🔥 Firebase initialized (Release mode)")
        #endif
        #else
        #if DEBUG
        print("⚠️ Firebase not available - using mock implementations")
        #endif
        #endif
        
        return true
    }

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
    }
}
