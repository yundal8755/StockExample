//
//  HomeView.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import UIKit

class HomeView: UIView {
    
    // appbar
    let homeAppBar = HomeAppBar()
    
    // search bar
    
    //
    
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
        
        
        // 벨 + 설정 버튼
    }
    
    private func setupLayout() {
        homeAppBar.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            homeAppBar.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            homeAppBar.leadingAnchor.constraint(equalTo: leadingAnchor),
            homeAppBar.trailingAnchor.constraint(equalTo: trailingAnchor),
            homeAppBar.heightAnchor.constraint(equalTo: heightAnchor),
        ])
    }
    
    private func setupUI() {

    }
}
