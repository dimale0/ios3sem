//
//  DIContainer.swift
//  NotesApp
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import Foundation
import Swinject
import NotesAPI
import NotesCore
import NotesImpl

public class DIContainer {
    public static let shared = DIContainer()
    
    private let container: Container
    
    private init() {
        container = Container()
        setupDependencies()
    }
    
    private func setupDependencies() {
        container.register(NotesRepositoryProtocol.self) { _ in
            LocalNotesRepository()
        }
        
        container.register(AnalyticsServiceProtocol.self) { _ in
            FirebaseAnalyticsService()
        }
        
        container.register(BDUIConfigServiceProtocol.self) { _ in
            FirebaseBDUIConfigService()
        }
    }
    
    public func resolve<T>(_ type: T.Type) -> T {
        guard let resolved = container.resolve(T.self) else {
            fatalError("Failed to resolve \(T.self)")
        }
        return resolved
    }
}
