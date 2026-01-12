//
//  NotesAppUITests.swift
//  NotesAppUITests
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import XCTest

final class NotesAppUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    func testCreateNote() throws {
        let addButton = app.buttons["+"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        
        addButton.tap()
        
        let titleField = app.textFields["Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 2))
        titleField.tap()
        titleField.typeText("Test Note")
        
        let contentTextView = app.textViews.firstMatch
        if contentTextView.exists {
            contentTextView.tap()
            contentTextView.typeText("This is a test note content")
        }
        
        let saveButton = app.buttons["Save"]
        XCTAssertTrue(saveButton.exists)
        saveButton.tap()
        
        let noteCell = app.tables.cells.containing(.staticText, identifier: "Test Note").firstMatch
        XCTAssertTrue(noteCell.waitForExistence(timeout: 2))
    }
    
    func testSearchNotes() throws {
        try testCreateNote()
        
        let searchBar = app.searchFields.firstMatch
        if searchBar.exists {
            searchBar.tap()
            searchBar.typeText("Test")

            let noteCell = app.tables.cells.containing(.staticText, identifier: "Test Note").firstMatch
            XCTAssertTrue(noteCell.waitForExistence(timeout: 2))
        }
    }
    
    func testDeleteNote() throws {
        try testCreateNote()
        
        let noteCell = app.tables.cells.containing(.staticText, identifier: "Test Note").firstMatch
        XCTAssertTrue(noteCell.waitForExistence(timeout: 2))
        
        noteCell.swipeLeft()
        let deleteButton = app.buttons["Delete"]
        if deleteButton.exists {
            deleteButton.tap()
        }
        
        XCTAssertFalse(noteCell.exists)
    }
}
