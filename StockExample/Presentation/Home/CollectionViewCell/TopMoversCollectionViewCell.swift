//
//  TopMoversCollectionViewCell.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import UIKit
import SnapKit

struct TopMoversSectionModel: Hashable, Sendable {
    let titleNumber: Int
    let color: UIColor
}

final class TopMoversCollectionViewCell: UICollectionViewCell {
    
    static let id: String = "TopMoversSectionId"
    
    private let titleNumber = UILabel()
    private var color = UIColor()
    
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
        
        addSubview(titleNumber)
    }
    
    private func setupLayout() {
        
        titleNumber.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.centerY.equalToSuperview()
        }
    }
    
    private func setupUI() {
        
        backgroundColor = color
    }
    
    func setupData(_ titleNumber: Int, _ color: UIColor) {
        self.titleNumber.text = String(titleNumber)
        self.color = color
    }
}
