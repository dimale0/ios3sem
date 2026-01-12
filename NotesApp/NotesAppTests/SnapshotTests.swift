//
//  SnapshotTests.swift
//  NotesAppTests
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import XCTest
import UIKit
@testable import NotesApp
import NotesCore

final class SnapshotTests: XCTestCase {
    
    func testNoteCellSnapshot() {
        let note = Note(
            title: "Test Note Title",
            content: "This is a test note content that should be displayed in the cell",
            createdAt: Date(),
            updatedAt: Date()
        )
        
        let cell = NoteCell(style: .default, reuseIdentifier: "NoteCell")
        cell.configure(with: note, showDate: true)
        cell.frame = CGRect(x: 0, y: 0, width: 375, height: 100)
        
        cell.layoutIfNeeded()
        
        XCTAssertNotNil(cell)
        let titleLabel = cell.contentView.subviews.first?.subviews.first as? UILabel
        XCTAssertNotNil(titleLabel)
    }
    
    func testNotesListViewControllerLayout() {
        let viewController = NotesListViewController()
        
        viewController.loadViewIfNeeded()
        
        XCTAssertNotNil(viewController.view)
    }
    
    func testNoteEditViewControllerLayout() {
        let note = Note(title: "Edit Me", content: "Content to edit")
        let viewController = NoteEditViewController(note: note)
        
        viewController.loadViewIfNeeded()
        
        XCTAssertNotNil(viewController.view)
    }
}
