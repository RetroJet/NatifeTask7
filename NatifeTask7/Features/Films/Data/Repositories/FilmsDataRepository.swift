//
//  FilmsDataRepository.swift
//  NatifeTask7
//
//  Created by Nazar on 24.04.2026.
//

import Foundation

nonisolated final class FilmsDataRepository {
    
    // MARK: - Properties
    
    private let networkService: any NetworkServiceProtocol
    private let cacheRepository: any FilmsCacheRepositoryProtocol
    private let networkMonitor: any NetworkMonitorProtocol
    
    // MARK: - Initialization
    
    init(
        networkService: any NetworkServiceProtocol,
        cacheRepository: any FilmsCacheRepositoryProtocol,
        networkMonitor: any NetworkMonitorProtocol
    ) {
        self.networkService = networkService
        self.cacheRepository = cacheRepository
        self.networkMonitor = networkMonitor
    }
}

// MARK: - FilmsDataRepositoryProtocol

extension FilmsDataRepository: FilmsDataRepositoryProtocol {
    func fetchFilms(page: Int) async throws -> FilmsPage {
        guard await networkMonitor.isConnected else {
            let cached = cacheRepository.fetchFilms()
            return FilmsPage(page: 1, totalPages: 1, films: cached)
        }
        let response: FilmsListResponse = try await networkService.request(from: FilmsEndpoint.popular(page: page))
        let page = FilmsListMapper.toDomain(response)
        if page.page == 1 {
            cacheRepository.clearFilms()
        }
        cacheRepository.saveFilms(page.films)
        return page
    }
    
    func fetchGenres() async throws -> [GenresInfo] {
        guard await networkMonitor.isConnected else {
            return cacheRepository.fetchGenres()
        }
        let response: GenresResponse = try await networkService.request(from: GenresEndpoint.genres)
        let genres = GenresMapper.toDomain(response)
        cacheRepository.saveGenres(genres)
        return genres
    }
    
    func fetchFilm(by id: Int) async throws -> FilmDetailInfo {
        let response: FilmDetailDTO = try await networkService.request(from: FilmEndpoint.detail(id: id))
        return FilmDetailMapper.toDomain(response)
    }
    
    func fetchTrailer(by id: Int) async throws -> TrailerInfo? {
        let response: TrailerResponse = try await networkService.request(from: FilmEndpoint.trailer(id: id))
        return TrailerMapper.toDomain(response)
    }
    
    var isConnected: Bool {
        get async { await networkMonitor.isConnected }
    }
}
