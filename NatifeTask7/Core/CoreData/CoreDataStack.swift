//
//  CoreDataStack.swift
//  NatifeTask7
//
//  Created by Nazar on 18.05.2026.
//

import CoreData

protocol CoreDataStackProtocol {
    var context: NSManagedObjectContext { get }
}

final class CoreDataStack: CoreDataStackProtocol {
    
    // MARK: - Properties
    
    private let container: NSPersistentContainer
    
    var context: NSManagedObjectContext {
        container.viewContext
    }
    
    // MARK: - Initialization
    
    init() {
        container = NSPersistentContainer(name: "db")
        container.loadPersistentStores { _, error in
            if let error {
                fatalError("\(Constant.ErrorText.failedToLoad): \(error)")
            }
        }
    }
}

// MARK: - Internal Methods

private extension CoreDataStack {
    enum Constant {
        enum ErrorText {
            static let failedToLoad = "Core Data failed to load"
        }
    }
}


