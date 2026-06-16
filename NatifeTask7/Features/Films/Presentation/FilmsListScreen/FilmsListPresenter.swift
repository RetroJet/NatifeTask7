//
//  FilmsListPresenter.swift
//  NatifeTask7
//
//  Created by Nazar on 23.04.2026.
//

import Foundation

enum SortOption: String, CaseIterable {
    case all = "sort_all"
    case ratingDesc = "sort_rating_desc"
    case ratingAsc = "sort_rating_asc"
    case yearDesc = "sort_year_desc"
    case yearAsc = "sort_year_asc"
    
    var title: String {
        String(localized: String.LocalizationValue(rawValue))
    }
}

enum FilmsListPresenterAction {
    case onLoad
    case onScrollNearEnd
    case onPullToRefresh
    case onFilmSelect(Int)
    case onSortSelect(SortOption)
    case onSearchTextChange(String)
}

protocol FilmsListPresenterProtocol: AnyObject {
    var currentSort: SortOption { get }
    func perform(with action: FilmsListPresenterAction)
}

final class FilmsListPresenter {
    
    // MARK: - Properties
    
    private var totalPages = 1
    private var currentPage = 1
    private var allFilms: [FilmsPage.FilmsListInfo] = []
    private var isLoading = false
    private var genres: [GenresInfo] = []
    private var loadTask: Task<Void, Never>?
    private var searchTask: Task<Void, Never>?
    private var currentQuery = Constant.Search.currentQuery
    private(set) var currentSort: SortOption = .all
    
    private weak var viewController: FilmsListViewControllerProtocol?
    private let viewStateFactory: FilmsListViewStateFactoryProtocol
    private let dataRepository: any FilmsDataRepositoryProtocol
    private let router: FilmsListRouterProtocol
    
    // MARK: - Initialization
    
    init(
        viewController: FilmsListViewControllerProtocol,
        viewStateFactory: FilmsListViewStateFactoryProtocol,
        dataRepository: any FilmsDataRepositoryProtocol,
        router: FilmsListRouterProtocol
    ) {
        self.viewController = viewController
        self.viewStateFactory = viewStateFactory
        self.dataRepository = dataRepository
        self.router = router
    }
}

// MARK: - FilmsListPresenterProtocol

extension FilmsListPresenter: FilmsListPresenterProtocol {
    func perform(with action: FilmsListPresenterAction) {
        switch action {
        case .onLoad:
            loadTask?.cancel()
            loadTask = Task { await loadInitial() }
        case .onScrollNearEnd:
            Task { await loadNextPage() }
        case .onPullToRefresh:
            loadTask?.cancel()
            loadTask = Task { await loadInitial(showLoader: false) }
        case .onFilmSelect(let id):
            selectFilm(id)
        case .onSortSelect(let option):
            currentSort = option
            Task { await render() }
        case .onSearchTextChange(let text):
            searchTask?.cancel()
            searchTask = Task { await search(text) }
        }
    }
}

// MARK: - Private Methods

private extension FilmsListPresenter {
    func makeState(films: [FilmsPage.FilmsListInfo], genres: [GenresInfo]) -> [FilmsListViewState.Item] {
        viewStateFactory.make(FilmsListViewStateFactoryInput(films: films, genres: genres))
    }
    
    func loadInitial(showLoader: Bool = true) async {
        if showLoader {
            await MainActor.run {
                viewController?.render(viewStateFactory.makeLoading())
            }
        }
        
        do {
            async let filmsPage = dataRepository.fetchFilms(page: 1)
            async let genresList = dataRepository.fetchGenres()
            
            let page = try await filmsPage
            genres = try await genresList
            allFilms = page.films
            currentPage = 1
            totalPages = page.totalPages
            
            await render()
        } catch {
            guard !Task.isCancelled else { return }
            await handle(error)
        }
    }
    
    func loadNextPage() async {
        guard !isLoading, currentPage < totalPages else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            let nextPage = currentPage + 1
            let page = try await dataRepository.fetchFilms(page: nextPage)
            let existingIds = Set(allFilms.map(\.id))
            let newFilms = page.films.filter { !existingIds.contains($0.id) }
            allFilms += newFilms
            
            currentPage = page.page
            await render(animated: false)
        } catch {
            guard !Task.isCancelled else { return }
            await handle(error)
        }
    }
    
    func render(animated: Bool = true) async {
        let trimmed = currentQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let films = trimmed.count >= Constant.Search.minSearchLength
        ? allFilms.filter { $0.title.range(of: trimmed, options: .caseInsensitive) != nil }
        : allFilms
        let items = makeState(films: sorted(films), genres: genres)
        await MainActor.run {
            viewController?.render(viewStateFactory.makeContent(items, animated: animated))
        }
    }
    
    func handle(_ error: Error) async {
        print("\(Constant.ErrorText.fetchFilms): \(error)")
        await MainActor.run {
            if case NetworkError.noInternet = error {
                viewController?.render(viewStateFactory.makeError(error.localizedDescription))
            } else {
                viewController?.render(viewStateFactory.makeError(CommonText.errorMessage))
            }
        }
    }
    
    func search(_ query: String) async {
        currentQuery = query
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= Constant.Search.minSearchLength else {
            await render()
            return
        }
        try? await Task.sleep(nanoseconds: Constant.Search.nanoseconds)
        guard !Task.isCancelled else { return }
        await render()
    }
    
    func sorted(_ films: [FilmsPage.FilmsListInfo]) -> [FilmsPage.FilmsListInfo] {
        switch currentSort {
        case .all:
            return films
        case .ratingDesc:
            return films.sorted { $0.rating > $1.rating }
        case .ratingAsc:
            return films.sorted { $0.rating < $1.rating }
        case .yearDesc:
            return films.sorted {
                Constant.dateFormatter.date(from: $0.date) ?? .distantPast >
                Constant.dateFormatter.date(from: $1.date) ?? .distantPast
            }
        case .yearAsc:
            return films.sorted {
                Constant.dateFormatter.date(from: $0.date) ?? .distantPast <
                Constant.dateFormatter.date(from: $1.date) ?? .distantPast
            }
        }
    }
    
    func selectFilm(_ id: Int) {
        guard let film = allFilms.first(where: { $0.id == id }) else { return }
        Task {
            guard await dataRepository.isConnected else {
                await handle(NetworkError.noInternet)
                return
            }
            router.openFilmDetail(id, title: film.title)
        }
    }
    
    enum Constant {
        static let dateFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            return formatter
        }()
        
        enum Search {
            static let currentQuery = ""
            static let minSearchLength = 2
            static let nanoseconds: UInt64 = 500_000_000
        }
        
        enum ErrorText {
            static let fetchFilms = "Failed to fetch films"
        }
    }
}
