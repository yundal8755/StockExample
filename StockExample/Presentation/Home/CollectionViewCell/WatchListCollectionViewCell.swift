//
//  WatchListCollectionViewCell.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import UIKit
import SnapKit

struct WatchListSectionModel: Hashable, Sendable {
    let titleText: String
}

final class WatchListCollectionViewCell: UICollectionViewCell {
    
    static let id: String = "WatchListSectionId"
    
    private let titleText = UILabel()
    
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
        
        addSubview(titleText)
    }
    
    private func setupLayout() {
        
        titleText.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.centerY.equalToSuperview()
        }
    }
    
    private func setupUI() {
        
        backgroundColor = .red
    }
    
    func setupData(_ titleText: String) {
        self.titleText.text = titleText
    }
}
