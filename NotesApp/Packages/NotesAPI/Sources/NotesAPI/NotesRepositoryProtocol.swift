//
//  NotesRepositoryProtocol.swift
//  NotesAPI
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import Foundation
import NotesCore

public protocol NotesRepositoryProtocol: Actor {
    func getAllNotes() async throws -> [Note]
    func getNote(id: UUID) async throws -> Note?
    func createNote(_ note: Note) async throws
    func updateNote(_ note: Note) async throws
    func deleteNote(id: UUID) async throws
    func searchNotes(query: String) async throws -> [Note]
}
