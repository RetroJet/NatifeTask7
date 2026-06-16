//
//  FilmsCacheRepository.swift
//  NatifeTask7
//
//  Created by Nazar on 18.05.2026.
//

import SwiftData

protocol FilmsCacheRepositoryProtocol {
    func saveFilms(_ films: [FilmsPage.FilmsListInfo])
    func saveGenres(_ genres: [GenresInfo])
    func fetchFilms() -> [FilmsPage.FilmsListInfo]
    func fetchGenres() -> [GenresInfo]
    func clearFilms()
}

final class FilmsCacheRepository {
    
    // MARK: - Properties
    
    private let context: ModelContext
    
    // MARK: - Initialization
    
    init(context: ModelContext) {
        self.context = context
    }
}

// MARK: - FilmsCacheRepositoryProtocol

extension FilmsCacheRepository: FilmsCacheRepositoryProtocol {
    func saveFilms(_ films: [FilmsPage.FilmsListInfo]) {
        for film in films {
            let entity = FilmListEntity(
                id: film.id,
                title: film.title,
                poster: film.poster ?? "",
                rating: film.rating,
                date: film.date,
                genreIds: film.genreIds
            )
            context.insert(entity)
        }
        
        try? context.save()
    }
    
    func saveGenres(_ genres: [GenresInfo]) {
        clearGenres()
        for genre in genres {
            let entity = GenreEntity(
                id: genre.id,
                name: genre.name
            )
            context.insert(entity)
        }
        try? context.save()
    }
    
    func fetchFilms() -> [FilmsPage.FilmsListInfo] {
        let descriptor = FetchDescriptor<FilmListEntity>()
        guard let entities = try? context.fetch(descriptor) else { return [] }
        return entities.map {
            FilmsPage.FilmsListInfo(
                id: $0.id,
                poster: $0.poster,
                title: $0.title,
                genreIds: $0.genreIds,
                rating: $0.rating,
                date: $0.date
            )
        }
    }
    
    func fetchGenres() -> [GenresInfo] {
        let descriptor = FetchDescriptor<GenreEntity>()
        guard let entities = try? context.fetch(descriptor) else { return [] }
        return entities.map {
            GenresInfo(id: $0.id, name: $0.name)
        }
    }
    
    func clearFilms() {
        try? context.delete(model: FilmListEntity.self)
    }
}

// MARK: - Private Methods

private extension FilmsCacheRepository {
    func clearGenres() {
        try? context.delete(model: GenreEntity.self)
    }
}
