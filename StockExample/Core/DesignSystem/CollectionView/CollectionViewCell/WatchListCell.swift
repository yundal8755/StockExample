//
//  WatchListCollectionViewCell.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import UIKit
import SnapKit

nonisolated struct WatchListCellModel: Hashable, Sendable {
    let ticker: String
    let name: String
    let price: String
    let changeRate: String
    let chartValues: [Double]
}

final class WatchListCell: BaseCollectionViewCell {
    static let id: String = "WatchListSectionId"

    private let ticker = UILabel()
    private let name = UILabel()
    private let price = UILabel()
    private let changeRate = UILabel()
    private let chartView = StockLineChartView()

    override func setupHierachy() {
        contentView.addSubview(ticker)
        contentView.addSubview(name)
        contentView.addSubview(price)
        contentView.addSubview(changeRate)
        contentView.addSubview(chartView)
    }

    override func setupLayout() {
        ticker.snp.makeConstraints {
            $0.top.equalToSuperview().offset(8)
            $0.leading.equalToSuperview().offset(8)
        }

        name.snp.makeConstraints {
            $0.top.equalTo(ticker.snp.bottom).offset(4)
            $0.leading.equalToSuperview().offset(8)
        }

        price.snp.makeConstraints {
            $0.top.equalTo(name.snp.bottom).offset(4)
            $0.leading.equalToSuperview().offset(8)
        }

        changeRate.snp.makeConstraints {
            $0.top.equalTo(price.snp.bottom).offset(4)
            $0.leading.equalToSuperview().offset(8)
        }

        // TODO: 12/09(수) multipliedBy 이거 뭐지
        chartView.snp.makeConstraints {
            $0.top.equalTo(changeRate.snp.bottom).offset(2)
            $0.leading.trailing.equalToSuperview().inset(8)
            $0.height.equalTo(chartView.snp.width).multipliedBy(0.35)
            $0.bottom.equalToSuperview().inset(8)
        }
    }

    override func setupUI() {
        contentView.layer.cornerRadius = 16
        contentView.layer.borderColor = UIColor.darkGray.cgColor
        contentView.layer.borderWidth = 1
        contentView.backgroundColor = UIColor(hex: 0x1B2630)

        ticker.textColor = .white
        ticker.font = .systemFont(ofSize: 18)

        name.textColor = .lightGray
        name.font = .systemFont(ofSize: 14)

        price.textColor = .white
        price.font = .systemFont(ofSize: 20)

        changeRate.textColor = .systemGreen
    }

    func setupData(_ item: WatchListCellModel) {
        ticker.text = item.ticker
        name.text = item.name
        price.text = item.price
        changeRate.text = item.changeRate
        chartView.configure(values: item.chartValues)
    }
}
