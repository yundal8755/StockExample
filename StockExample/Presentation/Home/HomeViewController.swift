//
//  HomeViewController.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import UIKit

final class HomeViewController: UIViewController {
    
    private let homeView = HomeView()
    private let watchlistService = MockWatchlistService()
    private let topMoverService = MockTopMoverService()
    
    private var dataSource: UICollectionViewDiffableDataSource<HomeSection, HomeItem>?
    private var watchListItems: [WatchListSectionModel] = []
    private var topMoverItems: [TopMoverSectionModel] = []

    override func loadView() {
        view = homeView
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        homeView.collectionView.setCollectionViewLayout(makeLayout(), animated: false)
        
        setupDatasource()
        setupSectionHeaders()
        
        applySnapshot()
        
        loadMarketData()
    }
}


// MARK: - CollectionView Logic

extension HomeViewController {
    
    private func makeLayout() -> UICollectionViewCompositionalLayout {
        
        UICollectionViewCompositionalLayout { index, _ in
            switch HomeSection.allCases[index] {
            case .overview:
                return CollectionViewLayout.HomeCollection.overview()
                
            case .watchListSection:
                return CollectionViewLayout.HomeCollection.watchList()
                
            case .topMoverSection:
                return CollectionViewLayout.HomeCollection.topMover()
            }
        }
    }

    private func setupDatasource() {
        
        dataSource = UICollectionViewDiffableDataSource<HomeSection, HomeItem>(
            collectionView: homeView.collectionView,
            cellProvider: { collectionView, indexPath, itemIdentifier in
                
                switch itemIdentifier {
                case .nasdaq:
                    return collectionView.dequeueReusableCell(
                        withReuseIdentifier: NasdaqCollectionViewCell.id,
                        for: indexPath
                    )
                case .watchListSection(let model):
                    let reusableCell = collectionView.dequeueReusableCell(
                        withReuseIdentifier: WatchListCollectionViewCell.id,
                        for: indexPath
                    )
                    guard let cell = reusableCell as? WatchListCollectionViewCell
                    else { return nil }
                    cell.setupData(model)
                    return cell
                case .topMoverSection(let model):
                    let reusableCell = collectionView.dequeueReusableCell(
                        withReuseIdentifier: TopMoverCollectionViewCell.id,
                        for: indexPath
                    )
                    guard let cell = reusableCell as? TopMoverCollectionViewCell
                    else { return nil }
                    cell.setupData(model)
                    return cell
                }
            }
        )
    }

    private func setupSectionHeaders() {
        let watchlistButton = homeView.watchlistHeaderButton
        let topMoversButton = homeView.topMoversHeaderButton

        dataSource?.supplementaryViewProvider = { collectionView, kind, indexPath in
            let title: String
            let button: UIButton

            switch HomeSection.allCases[indexPath.section] {
            case .overview:
                return collectionView.dequeueReusableSupplementaryView(
                    ofKind: kind,
                    withReuseIdentifier: GreetSectionHeaderView.id,
                    for: indexPath
                )
            case .watchListSection:
                title = "Watchlist"
                button = watchlistButton
            case .topMoverSection:
                title = "Top Movers"
                button = topMoversButton
            }

            let reusableView = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: SectionTitleHeaderView.id,
                for: indexPath
            )
            guard let header = reusableView as? SectionTitleHeaderView else { return nil }
            header.configure(title: title, trailingView: button)
            return header
        }
    }

    private func applySnapshot() {
        
        var snapshot = NSDiffableDataSourceSnapshot<HomeSection, HomeItem>()
        
        snapshot.appendSections(HomeSection.allCases)
        
        snapshot.appendItems(
            [.nasdaq],
            toSection: .overview
        )
        
        snapshot.appendItems(
            watchListItems.map(HomeItem.watchListSection),
            toSection: .watchListSection
        )
        
        snapshot.appendItems(
            topMoverItems.map(HomeItem.topMoverSection),
            toSection: .topMoverSection
        )
        
        dataSource?.apply(snapshot, animatingDifferences: false)
    }
    
    private func loadMarketData() {
        
        Task { [weak self, watchlistService, topMoverService] in
            async let watchlist = watchlistService.fetchWatchlist()
            async let topMover = topMoverService.fetchTopMover()
            guard
                let (watchListItems, topMoverItems) = try? await (watchlist, topMover),
                let self
            else { return }

            self.watchListItems = watchListItems
            self.topMoverItems = topMoverItems
            applySnapshot()
        }
    }
}


// MARK: - CollectionView Model

nonisolated enum HomeSection: Hashable, Sendable, CaseIterable {
    case overview
    case watchListSection
    case topMoverSection
}

nonisolated enum HomeItem: Hashable, Sendable {
    case nasdaq
    case watchListSection(WatchListSectionModel)
    case topMoverSection(TopMoverSectionModel)
}
