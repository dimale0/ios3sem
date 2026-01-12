//
//  LocalNotesRepositoryTests.swift
//  NotesImplTests
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import XCTest
@testable import NotesImpl
@testable import NotesCore
import NotesAPI

final class LocalNotesRepositoryTests: XCTestCase {
    var repository: LocalNotesRepository!
    var testUserDefaults: UserDefaults!
    
    override func setUp() {
        super.setUp()
        testUserDefaults = UserDefaults(suiteName: "test_notes_repository")
        testUserDefaults.removePersistentDomain(forName: "test_notes_repository")
        repository = LocalNotesRepository(userDefaults: testUserDefaults)
    }
    
    override func tearDown() {
        testUserDefaults.removePersistentDomain(forName: "test_notes_repository")
        repository = nil
        testUserDefaults = nil
        super.tearDown()
    }
    
    func testCreateNote() async throws {
        let note = Note(title: "Test Note", content: "Test Content")
        
        try await repository.createNote(note)
        let allNotes = try await repository.getAllNotes()
        
        XCTAssertEqual(allNotes.count, 1)
        XCTAssertEqual(allNotes.first?.title, "Test Note")
        XCTAssertEqual(allNotes.first?.content, "Test Content")
    }
    
    func testGetAllNotes() async throws {
        let note1 = Note(title: "Note 1", content: "Content 1")
        let note2 = Note(title: "Note 2", content: "Content 2")
        
        try await repository.createNote(note1)
        try await repository.createNote(note2)
        let allNotes = try await repository.getAllNotes()
        
        XCTAssertEqual(allNotes.count, 2)
    }
    
    func testUpdateNote() async throws {
        let note = Note(title: "Original Title", content: "Original Content")
        try await repository.createNote(note)
        
        var updatedNote = note
        updatedNote.update(title: "Updated Title", content: "Updated Content")
        try await repository.updateNote(updatedNote)
        
        let retrievedNote = try await repository.getNote(id: note.id)
        
        XCTAssertNotNil(retrievedNote)
        XCTAssertEqual(retrievedNote?.title, "Updated Title")
        XCTAssertEqual(retrievedNote?.content, "Updated Content")
    }
    
    func testDeleteNote() async throws {
        let note = Note(title: "To Delete", content: "Content")
        try await repository.createNote(note)
        
        try await repository.deleteNote(id: note.id)
        let allNotes = try await repository.getAllNotes()
        
        XCTAssertEqual(allNotes.count, 0)
    }
    
    func testSearchNotes() async throws {
        let note1 = Note(title: "Apple", content: "Red fruit")
        let note2 = Note(title: "Banana", content: "Yellow fruit")
        let note3 = Note(title: "Orange", content: "Orange fruit")
        
        try await repository.createNote(note1)
        try await repository.createNote(note2)
        try await repository.createNote(note3)
        
        let results = try await repository.searchNotes(query: "Apple")
        
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.title, "Apple")
    }
    
    func testGetNoteById() async throws {
        let note = Note(title: "Test", content: "Content")
        try await repository.createNote(note)
        
        let retrievedNote = try await repository.getNote(id: note.id)
        
        XCTAssertNotNil(retrievedNote)
        XCTAssertEqual(retrievedNote?.id, note.id)
    }
}
