//
//  NotesViewModelTests.swift
//  NotesAppTests
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import XCTest
@testable import NotesApp
import NotesCore
import NotesAPI

@MainActor
final class NotesViewModelTests: XCTestCase {
    var viewModel: NotesViewModel!
    var mockRepository: MockNotesRepository!
    var mockAnalytics: MockAnalyticsService!
    var mockBDUI: MockBDUIConfigService!
    
    override func setUp() async throws {
        mockRepository = MockNotesRepository()
        mockAnalytics = MockAnalyticsService()
        mockBDUI = MockBDUIConfigService()
        
        viewModel = NotesViewModel(
            repository: mockRepository,
            analytics: mockAnalytics,
            bduiConfigService: mockBDUI
        )
    }
    
    func testLoadNotes() async {
        let testNotes = [
            Note(title: "Test 1", content: "Content 1"),
            Note(title: "Test 2", content: "Content 2")
        ]
        mockRepository.notes = testNotes
        
        await viewModel.loadNotes()
        
        XCTAssertEqual(viewModel.notes.count, 2)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    func testCreateNote() async {
        let title = "New Note"
        let content = "Note Content"
        
        await viewModel.createNote(title: title, content: content)
        await viewModel.loadNotes()
        
        XCTAssertEqual(mockRepository.notes.count, 1)
        XCTAssertEqual(mockRepository.notes.first?.title, title)
        XCTAssertEqual(mockRepository.notes.first?.content, content)
        XCTAssertTrue(mockAnalytics.trackedEvents.contains { $0.name == "note_created" })
    }
    
    func testDeleteNote() async {
        let note = Note(title: "To Delete", content: "Content")
        mockRepository.notes = [note]
        await viewModel.loadNotes()
        
        await viewModel.deleteNote(note)
        await viewModel.loadNotes()
        
        XCTAssertEqual(viewModel.notes.count, 0)
        XCTAssertTrue(mockAnalytics.trackedEvents.contains { $0.name == "note_deleted" })
    }
    
    func testSearchNotes() async {
        let notes = [
            Note(title: "Apple", content: "Red fruit"),
            Note(title: "Banana", content: "Yellow fruit"),
            Note(title: "Orange", content: "Orange fruit")
        ]
        mockRepository.notes = notes
        await viewModel.loadNotes()
        
        viewModel.searchText = "Apple"
        await viewModel.searchNotes()
        
        XCTAssertEqual(viewModel.notes.count, 1)
        XCTAssertEqual(viewModel.notes.first?.title, "Apple")
    }
}
actor MockNotesRepository: NotesRepositoryProtocol {
    var notes: [Note] = []
    
    func getAllNotes() async throws -> [Note] {
        notes.sorted { $0.updatedAt > $1.updatedAt }
    }
    
    func getNote(id: UUID) async throws -> Note? {
        notes.first { $0.id == id }
    }
    
    func createNote(_ note: Note) async throws {
        notes.append(note)
    }
    
    func updateNote(_ note: Note) async throws {
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
        }
    }
    
    func deleteNote(id: UUID) async throws {
        notes.removeAll { $0.id == id }
    }
    
    func searchNotes(query: String) async throws -> [Note] {
        let lowercaseQuery = query.lowercased()
        return notes.filter { note in
            note.title.lowercased().contains(lowercaseQuery) ||
            note.content.lowercased().contains(lowercaseQuery)
        }
    }
}

class MockAnalyticsService: AnalyticsServiceProtocol {
    struct TrackedEvent {
        let name: String
        let parameters: [String: Any]?
    }
    
    var trackedEvents: [TrackedEvent] = []
    
    func trackEvent(_ eventName: String, parameters: [String: Any]?) {
        trackedEvents.append(TrackedEvent(name: eventName, parameters: parameters))
    }
    
    func trackScreen(_ screenName: String) {
        trackedEvents.append(TrackedEvent(name: "screen_view", parameters: ["screen": screenName]))
    }
}

class MockBDUIConfigService: BDUIConfigServiceProtocol {
    var config = BDUIConfig(
        showSearch: true,
        maxNotesCount: 1000,
        showCreationDate: true,
        primaryColor: "#007AFF"
    )
    
    func getConfig() async throws -> BDUIConfig {
        return config
    }
}
