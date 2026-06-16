//
//  GenresMapperTests.swift
//  NatifeTask7
//
//  Created by Nazar on 13.06.2026.
//

import Testing
@testable import NatifeTask7

struct GenresMapperTests {
    @Test func mapsResponseToDomain() {
        let response = GenresResponse(
            genres: [GenresResponse.GenresDTO(
                id: 28,
                name: "Action"
            )]
        )
        
        let result = GenresMapper.toDomain(response)
        
        #expect(result[0].id == 28)
        #expect(result[0].name == "Action")
    }
    
    @Test func mapsEmptyResults() {
        let response = GenresResponse(genres: [])
        
        let result = GenresMapper.toDomain(response)
        
        #expect(result.isEmpty)
    }
}

