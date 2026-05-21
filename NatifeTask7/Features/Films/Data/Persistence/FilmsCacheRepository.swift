//
//  FilmsCacheRepository.swift
//  NatifeTask7
//
//  Created by Nazar on 18.05.2026.
//

import CoreData

protocol FilmsCacheRepositoryProtocol {
    func saveFilms(_ films: [FilmsPage.FilmsListInfo])
    func saveGenres(_ genres: [GenresInfo])
    func fetchFilms() -> [FilmsPage.FilmsListInfo]
    func fetchGenres() -> [GenresInfo]
    func clearFilms()
}

final class FilmsCacheRepository {
    
    // MARK: - Properties
    
    private let context: NSManagedObjectContext
    
    // MARK: - Initialization
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
}

// MARK: - FilmsCacheRepositoryProtocol

extension FilmsCacheRepository: FilmsCacheRepositoryProtocol {
    func saveFilms(_ films: [FilmsPage.FilmsListInfo]) {
        let existingIds = Set(fetchFilms().map(\.id))
        for film in films where !existingIds.contains(film.id) {
            let entity = FilmListEntity(context: context)
            entity.id = Int32(film.id)
            entity.title = film.title
            entity.poster = film.poster
            entity.rating = film.rating
            entity.date = film.date
            entity.genreIds = film.genreIds as NSArray
        }
        try? context.save()
    }
    
    func saveGenres(_ genres: [GenresInfo]) {
        clearGenres()
        for genre in genres {
            let entity = GenreEntity(context: context)
            entity.id = Int32(genre.id)
            entity.name = genre.name
        }
        try? context.save()
    }
    
    func fetchFilms() -> [FilmsPage.FilmsListInfo] {
        let request = FilmListEntity.fetchRequest()
        guard let entities = try? context.fetch(request) else { return [] }
        return entities.map {
            FilmsPage.FilmsListInfo(
                id: Int($0.id),
                poster: $0.poster,
                title: $0.title ?? "",
                genreIds: ($0.genreIds as? [Int]) ?? [],
                rating: $0.rating,
                date: $0.date ?? ""
            )
        }
    }
    
    func fetchGenres() -> [GenresInfo] {
        let request = GenreEntity.fetchRequest()
        guard let entities = try? context.fetch(request) else { return [] }
        return entities.map {
            GenresInfo(id: Int($0.id), name: $0.name ?? "")
        }
    }
    
    func clearFilms() {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "FilmListEntity")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        _ = try? context.execute(deleteRequest)
        context.reset()
    }
}

// MARK: - Private Methods

private extension FilmsCacheRepository {
    func clearGenres() {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "GenreEntity")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        _ = try? context.execute(deleteRequest)
        context.reset()
    }
}
