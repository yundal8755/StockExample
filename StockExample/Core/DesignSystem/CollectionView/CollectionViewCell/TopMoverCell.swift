//
//  TopMoverCollectionViewCell.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import UIKit
import SnapKit

nonisolated struct TopMoverCellModel: Hashable, Sendable {
    let ticker: String
    let price: String
    let changeRate: String
}

final class TopMoverCell: BaseCollectionViewCell {
    static let id = "TopMoverSectionId"

    private let updownAsset = UIImageView()
    private let ticker = UILabel()
    private let price = UILabel()
    private let changeRate = UILabel()

    override func setupHierachy() {

        contentView.addSubview(updownAsset)
        contentView.addSubview(ticker)
        contentView.addSubview(price)
        contentView.addSubview(changeRate)
    }

    override func setupLayout() {

        updownAsset.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(8)
            $0.centerY.equalToSuperview()
        }

        ticker.snp.makeConstraints {
            $0.top.equalToSuperview().offset(8)
            $0.leading.equalTo(updownAsset.snp.trailing).offset(8)
        }

        price.snp.makeConstraints {
            $0.top.equalTo(ticker.snp.bottom).offset(4)
            $0.leading.equalTo(updownAsset.snp.trailing).offset(8)
            $0.bottom.equalToSuperview().inset(8)
        }

        changeRate.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.trailing.equalToSuperview().offset(-8)
        }
    }

    override func setupUI() {

        contentView.backgroundColor = UIColor(hex: 0x1B2630)

        contentView.layer.borderColor = UIColor.darkGray.cgColor
        contentView.layer.borderWidth = 1
        contentView.layer.cornerRadius = 16

        ticker.textColor = .white
        price.textColor = .lightGray
        changeRate.textColor = .systemGreen

        updownAsset.image = UIImage(systemName: "arrow.up")
        updownAsset.tintColor = .systemGreen
    }

    func setupData(_ item: TopMoverCellModel) {
        ticker.text = item.ticker
        price.text = item.price
        changeRate.text = item.changeRate
    }
}
