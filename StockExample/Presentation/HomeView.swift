//
//  HomeView.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import UIKit

class HomeView: UIView {
    
    private let homeAppBar = HomeAppBar()
    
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
        addSubview(tableView)
    }
    
    private func setupLayout() {
        [homeAppBar, tableView].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        
        NSLayoutConstraint.activate([
            homeAppBar.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            homeAppBar.leadingAnchor.constraint(equalTo: leadingAnchor),
            homeAppBar.trailingAnchor.constraint(equalTo: trailingAnchor),
            homeAppBar.heightAnchor.constraint(equalToConstant: 50),

            tableView.topAnchor.constraint(equalTo: homeAppBar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor),
        ])
    }
    
    private func setupUI() {
        overrideUserInterfaceStyle = .dark
        backgroundColor = .black
    }
}
