//
//  NotesValidatorTests.swift
//  NotesCoreTests
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import XCTest
@testable import NotesCore

final class NotesValidatorTests: XCTestCase {
    var validator: NotesValidator!
    
    override func setUp() {
        super.setUp()
        validator = NotesValidator()
    }
    
    func testValidateTitle_Valid() {
        let result = validator.validateTitle("Valid Title")
        XCTAssertTrue(result.isValid)
        XCTAssertNil(result.errorMessage)
    }
    
    func testValidateTitle_Empty() {
        let result = validator.validateTitle("   ")
        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.errorMessage, "Title cannot be empty")
    }
    
    func testValidateTitle_TooLong() {
        let longTitle = String(repeating: "a", count: 101)
        let result = validator.validateTitle(longTitle)
        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.errorMessage, "Title is too long (max 100 characters)")
    }
    
    func testValidateContent_Valid() {
        let result = validator.validateContent("Valid content")
        XCTAssertTrue(result.isValid)
    }
    
    func testValidateContent_TooLong() {
        let longContent = String(repeating: "a", count: 10001)
        let result = validator.validateContent(longContent)
        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.errorMessage, "Content is too long (max 10000 characters)")
    }
}
