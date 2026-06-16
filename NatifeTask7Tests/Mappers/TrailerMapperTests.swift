//
//  TrailerMapperTests.swift
//  NatifeTask7Tests
//
//  Created by Nazar on 13.06.2026.
//

import Testing
@testable import NatifeTask7

struct TrailerMapperTest {
    @Test func mapsResponseToDomain() {
        let response = TrailerResponse(
            results: [TrailerResponse.TrailerDTO(
                key: "key777",
                site: "YouTube",
                type: "Trailer"
            )]
        )
        
        let result = TrailerMapper.toDomain(response)
        
        #expect(result?.key == "key777")
    }
    
    @Test func mapsEmptyResults() {
        let response = TrailerResponse(results: [])
        
        let result = TrailerMapper.toDomain(response)
        
        #expect(result == nil)
    }
    
    @Test func mapsNonYouTube() {
        let response = TrailerResponse(
            results: [TrailerResponse.TrailerDTO(
                key: "key777",
                site: "Vimeo",
                type: "Trailer"
            )]
        )
        
        let result = TrailerMapper.toDomain(response)
        
        #expect(result == nil)
    }
    
    @Test func mapsNonTrailerType() {
        let response = TrailerResponse(
            results: [TrailerResponse.TrailerDTO(
                key: "key777",
                site: "YouTube",
                type: "Teaser"
            )]
        )
        
        let result = TrailerMapper.toDomain(response)
        
        #expect(result == nil)
    }
}
