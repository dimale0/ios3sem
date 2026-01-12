//
//  NotesViewModel.swift
//  NotesApp
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import Foundation
import Combine
import NotesCore
import NotesAPI

@MainActor
class NotesViewModel: ObservableObject {
    @Published var notes: [Note] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var bduiConfig: BDUIConfig?
    
    private let repository: NotesRepositoryProtocol
    private let analytics: AnalyticsServiceProtocol
    private let bduiConfigService: BDUIConfigServiceProtocol
    
    private var allNotes: [Note] = []
    
    init(
        repository: NotesRepositoryProtocol,
        analytics: AnalyticsServiceProtocol,
        bduiConfigService: BDUIConfigServiceProtocol
    ) {
        self.repository = repository
        self.analytics = analytics
        self.bduiConfigService = bduiConfigService
    }
    
    func loadNotes() async {
        isLoading = true
        errorMessage = nil
        
        analytics.trackEvent("notes_load_started", parameters: nil)
        
        do {
            allNotes = try await repository.getAllNotes()
            filterNotes()
            analytics.trackEvent("notes_load_success", parameters: ["count": allNotes.count])
        } catch {
            errorMessage = "Failed to load notes: \(error.localizedDescription)"
            analytics.trackEvent("notes_load_error", parameters: ["error": error.localizedDescription])
            #if DEBUG
            print("Error loading notes: \(error)")
            #endif
        }
        
        isLoading = false
    }
    
    func loadBDUIConfig() async {
        do {
            bduiConfig = try await bduiConfigService.getConfig()
        } catch {
            #if DEBUG
            print("Error loading BDUI config: \(error)")
            #endif
            bduiConfig = BDUIConfig(
                showSearch: true,
                maxNotesCount: 1000,
                showCreationDate: true,
                primaryColor: "#007AFF"
            )
        }
    }
    
    func createNote(title: String, content: String) async {
        let validator = NotesValidator()
        guard validator.validateTitle(title).isValid else {
            errorMessage = validator.validateTitle(title).errorMessage
            return
        }
        
        var newNote = Note(title: title, content: content)
        
        analytics.trackEvent("note_created", parameters: [
            "title_length": title.count,
            "content_length": content.count
        ])
        
        do {
            try await repository.createNote(newNote)
            await loadNotes()
        } catch {
            errorMessage = "Failed to create note: \(error.localizedDescription)"
            analytics.trackEvent("note_create_error", parameters: ["error": error.localizedDescription])
        }
    }
    
    func updateNote(_ note: Note) async {
        var updatedNote = note
        updatedNote.updatedAt = Date()
        
        analytics.trackEvent("note_updated", parameters: ["note_id": note.id.uuidString])
        
        do {
            try await repository.updateNote(updatedNote)
            await loadNotes()
        } catch {
            errorMessage = "Failed to update note: \(error.localizedDescription)"
            analytics.trackEvent("note_update_error", parameters: ["error": error.localizedDescription])
        }
    }
    
    func deleteNote(_ note: Note) async {
        analytics.trackEvent("note_deleted", parameters: ["note_id": note.id.uuidString])
        
        do {
            try await repository.deleteNote(id: note.id)
            await loadNotes()
        } catch {
            errorMessage = "Failed to delete note: \(error.localizedDescription)"
            analytics.trackEvent("note_delete_error", parameters: ["error": error.localizedDescription])
        }
    }
    
    func searchNotes() async {
        guard !searchText.isEmpty else {
            filterNotes()
            return
        }
        
        analytics.trackEvent("notes_search", parameters: ["query": searchText])
        
        do {
            notes = try await repository.searchNotes(query: searchText)
        } catch {
            errorMessage = "Failed to search notes: \(error.localizedDescription)"
        }
    }
    
    private func filterNotes() {
        if searchText.isEmpty {
            notes = allNotes
        } else {
            let lowercaseQuery = searchText.lowercased()
            notes = allNotes.filter { note in
                note.title.lowercased().contains(lowercaseQuery) ||
                note.content.lowercased().contains(lowercaseQuery)
            }
        }
    }
    
    func onSearchTextChanged() {
        Task {
            await searchNotes()
        }
    }
}
