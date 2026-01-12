//
//  NoteTests.swift
//  NotesCoreTests
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import XCTest
@testable import NotesCore

final class NoteTests: XCTestCase {
    func testNoteCreation() {
        let note = Note(title: "Test", content: "Content")
        XCTAssertEqual(note.title, "Test")
        XCTAssertEqual(note.content, "Content")
        XCTAssertNotNil(note.id)
    }
    
    func testNoteValidation_Valid() {
        let note = Note(title: "Valid Title", content: "Content")
        XCTAssertTrue(note.isValid())
    }
    
    func testNoteValidation_Invalid_EmptyTitle() {
        let note = Note(title: "   ", content: "Content")
        XCTAssertFalse(note.isValid())
    }
    
    func testNoteUpdate() {
        var note = Note(title: "Old Title", content: "Old Content")
        let originalUpdatedAt = note.updatedAt
        
        Thread.sleep(forTimeInterval: 0.01)
        note.update(title: "New Title", content: "New Content")
        
        XCTAssertEqual(note.title, "New Title")
        XCTAssertEqual(note.content, "New Content")
        XCTAssertGreaterThan(note.updatedAt, originalUpdatedAt)
    }
}
