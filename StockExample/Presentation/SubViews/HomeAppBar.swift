//
//  HomeAppBar.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import UIKit

class HomeAppBar: UIView {
    private let logo = UIImageView()
    
    private let title = UILabel()
    
    private let bellIcon = UIImageView()
    
    private let settingIcon = UIImageView()
    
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
        addSubview(logo)
        addSubview(title)
        addSubview(bellIcon)
        addSubview(settingIcon)
    }
    
    private func setupLayout() {
        logo.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            logo.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            logo.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    private func setupUI() {
//        logo.image = UIImage(resource: .MarketIcons.trend)
//        
//        title.text = "StockExample"
//        
//        bellIcon.image = UIImage(resource: .MarketIcons.bell)
//        
//        settingIcon.image = UIImage(resource: .MarketIcons.settings)
    }
}
