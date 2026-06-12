//
//  FilmListEntity.swift
//  NatifeTask7
//
//  Created by Nazar on 09.06.2026.
//

import SwiftData

@Model
class FilmListEntity {
    @Attribute(.unique)
    var id: Int
    var title: String
    var poster: String?
    var rating: Double
    var date: String
    var genreIds: [Int]
    
    init(
        id: Int,
        title: String,
        poster: String?,
        rating: Double,
        date: String,
        genreIds: [Int]
    ) {
        self.id = id
        self.title = title
        self.poster = poster
        self.rating = rating
        self.date = date
        self.genreIds = genreIds
    }
}
