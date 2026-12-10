//
//  HomeView.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import UIKit
import SnapKit

final class HomeView: BaseView {
    
    private let homeAppBar = HomeAppBar()

    let watchlistHeaderButton = UIButton(type: .system)
    let topMoversHeaderButton = UIButton(type: .system)
    
    let collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: UICollectionViewLayout()
    )

    override func setupHierachy() {
        
        addSubview(homeAppBar)
        addSubview(collectionView)
    }

    override func setupLayout() {
        
        homeAppBar.snp.makeConstraints {
            $0.top.equalTo(safeAreaLayoutGuide.snp.top)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(50)
        }
        
        collectionView.snp.makeConstraints {
            $0.top.equalTo(homeAppBar.snp.bottom)
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(safeAreaLayoutGuide.snp.bottom)
        }
    }

    override func setupUI() {
        
        backgroundColor = UIColor(hex: 0x08111A)
        collectionView.backgroundColor = .clear

        setupWatchlistHeaderButton()
        setupTopMoversHeaderButton()
        
        collectionView.register(
            NasdaqCollectionViewCell.self,
            forCellWithReuseIdentifier: NasdaqCollectionViewCell.id
        )

        collectionView.register(
            GreetSectionHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: GreetSectionHeaderView.id
        )
        collectionView.register(
            SectionTitleHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: SectionTitleHeaderView.id
        )

        collectionView.register(
            WatchListCollectionViewCell.self,
            forCellWithReuseIdentifier: WatchListCollectionViewCell.id
        )

        collectionView.register(
            TopMoverCollectionViewCell.self,
            forCellWithReuseIdentifier: TopMoverCollectionViewCell.id
        )
    }

    private func setupWatchlistHeaderButton() {
        var config = UIButton.Configuration.plain()
        config.title = "See All"
        config.image = UIImage(systemName: "chevron.right")
        config.preferredSymbolConfigurationForImage = .init(pointSize: 10, weight: .medium)
        config.imagePlacement = .trailing
        config.imagePadding = 6
        config.contentInsets = .zero
        config.baseForegroundColor = .systemBlue
        watchlistHeaderButton.configuration = config
    }

    private func setupTopMoversHeaderButton() {
        var config = UIButton.Configuration.plain()
        config.title = "Today"
        config.image = UIImage(systemName: "chevron.down")
        config.preferredSymbolConfigurationForImage = .init(pointSize: 10, weight: .medium)
        config.imagePlacement = .trailing
        config.imagePadding = 6
        config.contentInsets = .zero
        config.indicator = .none
        config.baseForegroundColor = .lightGray
        topMoversHeaderButton.configuration = config

        topMoversHeaderButton.menu = UIMenu(options: .singleSelection, children: [
            UIAction(title: "Today", state: .on) { _ in },
            UIAction(title: "This Week") { _ in },
            UIAction(title: "This Month") { _ in },
        ])
        topMoversHeaderButton.showsMenuAsPrimaryAction = true
        topMoversHeaderButton.changesSelectionAsPrimaryAction = true
    }
}
