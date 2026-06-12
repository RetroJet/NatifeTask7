//
//  GenreEntity.swift
//  NatifeTask7
//
//  Created by Nazar on 09.06.2026.
//

import SwiftData

@Model
class GenreEntity {
    @Attribute(.unique)
    var id: Int
    var name: String
    
    init(id: Int, name: String) {
        self.id = id
        self.name = name
    }
}
