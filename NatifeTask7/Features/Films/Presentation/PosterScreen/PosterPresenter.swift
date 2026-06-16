//
//  PosterPresenter.swift
//  NatifeTask7
//
//  Created by Nazar on 06.05.2026.
//

import Foundation

enum PosterPresenterAction {
    case onLoad
    case onDismiss
}

protocol PosterPresenterProtocol: AnyObject {
    func perform(with action: PosterPresenterAction)
}

final class PosterPresenter {
    
    // MARK: - Properties
    
    private weak var viewController: PosterViewControllerProtocol?
    private let poster: URL?
    private let viewStateFactory: PosterViewStateFactoryProtocol
    private let router: PosterRouterProtocol
    
    // MARK: - Initialization
    
    init(
        poster: URL?,
        viewController: PosterViewControllerProtocol,
        viewStateFactory: PosterViewStateFactoryProtocol,
        router: PosterRouterProtocol
    ) {
        self.poster = poster
        self.viewController = viewController
        self.viewStateFactory = viewStateFactory
        self.router = router
    }
}

// MARK: - PosterPresenterProtocol

extension PosterPresenter: PosterPresenterProtocol {
    func perform(with action: PosterPresenterAction) {
        switch action {
        case .onLoad:
            let viewState = viewStateFactory.make(poster: poster)
            viewController?.render(viewState)
        case .onDismiss:
            router.dismiss()
        }
    }
}
