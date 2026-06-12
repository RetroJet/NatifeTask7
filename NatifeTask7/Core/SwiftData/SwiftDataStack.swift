//
//  SwiftDataStack.swift
//  NatifeTask7
//
//  Created by Nazar on 09.06.2026.
//

import SwiftData

protocol SwiftDataStackProtocol {
    var context: ModelContext { get }
}

class SwiftDataStack: SwiftDataStackProtocol {
    
    // MARK: - Properties
    
    let container: ModelContainer
    let context: ModelContext
    
    // MARK: - Initialization
    
    init() {
        let schema = Schema([FilmListEntity.self, GenreEntity.self])
        do {
            container = try ModelContainer(for: schema)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
        context = ModelContext(container)
    }
}
