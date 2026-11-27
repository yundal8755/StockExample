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
    
    private let header = QuoteColumns.header()
    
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
        addSubview(header)
        addSubview(tableView)
    }
    
    private func setupLayout() {
        [homeAppBar, header, tableView].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        
        NSLayoutConstraint.activate([
            homeAppBar.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            homeAppBar.leadingAnchor.constraint(equalTo: leadingAnchor),
            homeAppBar.trailingAnchor.constraint(equalTo: trailingAnchor),
            homeAppBar.heightAnchor.constraint(equalToConstant: 50),

            header.topAnchor.constraint(equalTo: homeAppBar.bottomAnchor),
            header.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor),
            header.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor),
            header.heightAnchor.constraint(equalToConstant: 36),

            tableView.topAnchor.constraint(equalTo: header.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor),
        ])
    }
    
    private func setupUI() {
        overrideUserInterfaceStyle = .dark
        backgroundColor = .black

        tableView.backgroundColor = .black
        tableView.rowHeight = 54
        tableView.separatorColor = .darkGray
        tableView.register(StockQuoteCell.self, forCellReuseIdentifier: StockQuoteCell.reuseID)

    }
}
