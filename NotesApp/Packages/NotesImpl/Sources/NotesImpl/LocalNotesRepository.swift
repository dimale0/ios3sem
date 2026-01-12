//
//  LocalNotesRepository.swift
//  NotesImpl
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import Foundation
import NotesCore
import NotesAPI

public actor LocalNotesRepository: NotesRepositoryProtocol {
    private let userDefaults: UserDefaults
    private let notesKey = "saved_notes"
    
    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    public func getAllNotes() async throws -> [Note] {
        guard let data = userDefaults.data(forKey: notesKey),
              let notes = try? JSONDecoder().decode([Note].self, from: data) else {
            return []
        }
        return notes.sorted { $0.updatedAt > $1.updatedAt }
    }
    
    public func getNote(id: UUID) async throws -> Note? {
        let notes = try await getAllNotes()
        return notes.first { $0.id == id }
    }
    
    public func createNote(_ note: Note) async throws {
        var notes = try await getAllNotes()
        notes.append(note)
        try await saveNotes(notes)
    }
    
    public func updateNote(_ note: Note) async throws {
        var notes = try await getAllNotes()
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
            try await saveNotes(notes)
        } else {
            throw NotesError.noteNotFound
        }
    }
    
    public func deleteNote(id: UUID) async throws {
        var notes = try await getAllNotes()
        notes.removeAll { $0.id == id }
        try await saveNotes(notes)
    }
    
    public func searchNotes(query: String) async throws -> [Note] {
        let notes = try await getAllNotes()
        let lowercaseQuery = query.lowercased()
        return notes.filter { note in
            note.title.lowercased().contains(lowercaseQuery) ||
            note.content.lowercased().contains(lowercaseQuery)
        }
    }
    
    private func saveNotes(_ notes: [Note]) async throws {
        let data = try JSONEncoder().encode(notes)
        userDefaults.set(data, forKey: notesKey)
    }
}

public enum NotesError: LocalizedError {
    case noteNotFound
    
    public var errorDescription: String? {
        switch self {
        case .noteNotFound:
            return "Note not found"
        }
    }
}
