//
//  NotesValidator.swift
//  NotesCore
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import Foundation

public struct NotesValidator {
    public init() {}
    
    public func validateTitle(_ title: String) -> ValidationResult {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return .invalid("Title cannot be empty")
        }
        if trimmed.count > 100 {
            return .invalid("Title is too long (max 100 characters)")
        }
        return .valid
    }
    
    public func validateContent(_ content: String) -> ValidationResult {
        if content.count > 10000 {
            return .invalid("Content is too long (max 10000 characters)")
        }
        return .valid
    }
}

public enum ValidationResult {
    case valid
    case invalid(String)
    
    public var isValid: Bool {
        if case .valid = self {
            return true
        }
        return false
    }
    
    public var errorMessage: String? {
        if case .invalid(let message) = self {
            return message
        }
        return nil
    }
}
