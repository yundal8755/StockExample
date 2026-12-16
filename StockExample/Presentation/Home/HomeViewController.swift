//
//  HomeViewController.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import UIKit
import RxSwift
import RxRelay

final class HomeViewController: BaseViewController {
    
    private let homeView = HomeView()
    private let viewModel = HomeViewModel()
    private let disposeBag = DisposeBag()
    private let watchlistService = MockWatchlistService()
    private let topMoverService = MockTopMoverService()
    
    private var dataSource: UICollectionViewDiffableDataSource<HomeSection, HomeItem>?
    private var nasdaqSummary: Nasdaq100ResponseDTO.Summary?
    private var watchListItems: [WatchListCellModel] = []
    private var topMoverItems: [TopMoverCellModel] = []

    override func loadView() {
        view = homeView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        homeView.collectionView.setCollectionViewLayout(makeLayout(), animated: false)
        setupDatasource()
        setupSectionHeaders()
        applySnapshot()
        
        setupBind()
        loadMarketData()
    }

}


// MARK: - Bind Logic

extension HomeViewController {

    private func setupBind() {
        let viewDidLoad = PublishRelay<Void>()

        let input = HomeViewModel.Input(
            viewDidLoad: viewDidLoad.asObservable()
        )

        let output = viewModel.transform(input: input)
        bindOutput(output: output)

        viewDidLoad.accept(())
    }

    private func bindOutput(output: HomeViewModel.Output) {
        output.nasdaq100
            .observe(on: MainScheduler.instance)
            .subscribe(
                with: self,
                onNext: { owner, summary in
                    owner.nasdaqSummary = summary

                    guard let dataSource = owner.dataSource else { return }

                    var snapshot = dataSource.snapshot()
                    snapshot.reconfigureItems([.nasdaq100Item])
                    dataSource.apply(snapshot, animatingDifferences: false)
                },
                onError: { _, error in
                    print("Nasdaq-100 조회 실패: \(error.localizedDescription)")
                }
            )
            .disposed(by: disposeBag)
    }
}


// MARK: - CollectionView Logic

extension HomeViewController {
    
    private func makeLayout() -> UICollectionViewCompositionalLayout {
        
        UICollectionViewCompositionalLayout { index, _ in
            switch HomeSection.allCases[index] {
            case .nasdaq100Section:
                return CollectionLayoutSection.Home.overview()
                
            case .watchListSection:
                return CollectionLayoutSection.Home.watchList()
                
            case .topMoverSection:
                return CollectionLayoutSection.Home.topMover()
            }
        }
    }

    private func setupDatasource() {
        
        dataSource = UICollectionViewDiffableDataSource<HomeSection, HomeItem>(
            collectionView: homeView.collectionView,
            cellProvider: { [weak self] collectionView, indexPath, itemIdentifier in

                switch itemIdentifier {
                case .nasdaq100Item:
                    let reusableCell = collectionView.dequeueReusableCell(
                        withReuseIdentifier: NasdaqCollectionViewCell.id,
                        for: indexPath
                    )
                    guard let cell = reusableCell as? NasdaqCollectionViewCell else {
                        return reusableCell
                    }

                    cell.setupData(self?.nasdaqSummary)
                    return cell
                    
                case .watchListItem(let model):
                    let reusableCell = collectionView.dequeueReusableCell(
                        withReuseIdentifier: WatchListCell.id,
                        for: indexPath
                    )
                    guard let cell = reusableCell as? WatchListCell
                    else { return nil }
                    cell.setupData(model)
                    return cell
                    
                case .topMoverItem(let model):
                    let reusableCell = collectionView.dequeueReusableCell(
                        withReuseIdentifier: TopMoverCell.id,
                        for: indexPath
                    )
                    guard let cell = reusableCell as? TopMoverCell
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
            case .nasdaq100Section:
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
            [.nasdaq100Item],
            toSection: .nasdaq100Section
        )
        
        snapshot.appendItems(
            watchListItems.map(HomeItem.watchListItem),
            toSection: .watchListSection
        )
        
        snapshot.appendItems(
            topMoverItems.map(HomeItem.topMoverItem),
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

enum HomeSection: Hashable, Sendable, CaseIterable {
    case nasdaq100Section
    case watchListSection
    case topMoverSection
}

enum HomeItem: Hashable, Sendable {
    case nasdaq100Item
    case watchListItem(WatchListCellModel)
    case topMoverItem(TopMoverCellModel)
}
