//
//  FilmsListMapperTests.swift
//  NatifeTask7Tests
//
//  Created by Nazar on 12.06.2026.
//

import Testing
@testable import NatifeTask7

struct FilmsListMapperTests {
    
    @Test func mapsResponceToDomain() {
        let response = FilmsListResponse(
            page: 1,
            totalPages: 5,
            results: [FilmsListResponse.FilmsListDTO(
                id: 123,
                posterPath: "/poster.jpg",
                title: "Inception",
                genreIds: [28, 12],
                voteAverage: 8.8,
                releaseDate: "2010-07-16"
            )]
        )
        
        let results = FilmsListMapper.toDomain(response)
        
        #expect(results.page == 1)
        #expect(results.totalPages == 5)
        #expect(results.films.count == 1)
        #expect(results.films[0].id == 123)
        #expect(results.films[0].poster == "/poster.jpg")
        #expect(results.films[0].title == "Inception")
        #expect(results.films[0].genreIds == [28, 12])
        #expect(results.films[0].rating == 8.8)
        #expect(results.films[0].date == "2010-07-16")
    }
    
    @Test func mapsEmptyResults() {
        let response = FilmsListResponse(
            page: 1,
            totalPages: 5,
            results: []
        )
        
        let result = FilmsListMapper.toDomain(response)
        
        #expect(result.films.isEmpty)
    }
    
    @Test func mapsPosterNil() {
        let dto = FilmsListResponse.FilmsListDTO(
            id: 1,
            posterPath: nil,
            title: "Inception",
            genreIds: [],
            voteAverage: 5.0,
            releaseDate: "2024-01-01"
        )
        
        let result = FilmsListMapper.toDomain(dto)
        
        #expect(result.poster == nil)
    }
}
