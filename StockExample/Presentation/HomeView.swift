//
//  HomeView.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import UIKit
import SnapKit

class HomeView: UIView {
    
    private let homeAppBar = HomeAppBar()
    private let greetSectionView = GreetSectionView()
    
    let tableView = UITableView(frame: .zero, style: .plain)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupHierachy()
        setupLayout()
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupHierachy() {
        addSubview(homeAppBar)
        addSubview(greetSectionView)
//        addSubview(tableView)
    }
    
    private func setupLayout() {
        
        directionalLayoutMargins = .init(top: 0, leading: 16, bottom: 0, trailing: 16)

        homeAppBar.snp.makeConstraints {
            $0.top.equalTo(safeAreaLayoutGuide.snp.top)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(50)
        }

        greetSectionView.snp.makeConstraints {
            $0.top.equalTo(homeAppBar.snp.bottom).offset(16)
            $0.leading.trailing.equalTo(layoutMarginsGuide)
        }

//        tableView.snp.makeConstraints {
//            $0.top.equalTo(homeAppBar.snp.bottom)
//            $0.leading.trailing.bottom.equalTo(safeAreaLayoutGuide)
//        }
    }

    private func setupUI() {
        overrideUserInterfaceStyle = .dark
        backgroundColor = .black
    }
}
