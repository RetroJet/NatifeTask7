//
//  FilmDetailMapperTests.swift
//  NatifeTask7
//
//  Created by Nazar on 13.06.2026.
//

import Testing
@testable import NatifeTask7

struct FilmDetailMapperTests {
    @Test func mapsResponseToDomain() {
        let response = FilmDetailDTO(
            id: 123,
            backdropPath: "/poster.jpg",
            title: "Inception",
            originCountry: ["AU", "USA"],
            releaseDate: "2010-07-16",
            genres: [GenresResponse.GenresDTO(
                id: 28,
                name: "Triller"
            )],
            voteAverage: 8.8,
            overview: "..."
        )
        
        let result = FilmDetailMapper.toDomain(response)
        
        #expect(result.id == 123)
        #expect(result.poster == "/poster.jpg")
        #expect(result.title == "Inception")
        #expect(result.country == ["AU", "USA"])
        #expect(result.date == "2010-07-16")
        #expect(result.genres == ["Triller"])
        #expect(result.rating == 8.8)
        #expect(result.description == "...")
    }
    
   @Test func mapsEmptyGenres() {
        let response = FilmDetailDTO(
            id: 123,
            backdropPath: "/poster.jpg",
            title: "Inception",
            originCountry: ["AU", "USA"],
            releaseDate: "2010-07-16",
            genres: [],
            voteAverage: 8.8,
            overview: "..."
        )
        
        let result = FilmDetailMapper.toDomain(response)
        
        #expect(result.genres == [])
    }

    @Test func mapsPosterNil() {
        let response = FilmDetailDTO(
            id: 123,
            backdropPath: nil,
            title: "Inception",
            originCountry: ["AU", "USA"],
            releaseDate: "2010-07-16",
            genres: [],
            voteAverage: 8.8,
            overview: "..."
        )
        
        let result = FilmDetailMapper.toDomain(response)
        
        #expect(result.poster == nil)
    }
}
