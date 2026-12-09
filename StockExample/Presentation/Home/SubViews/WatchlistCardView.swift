//
//  WatchlistCardView.swift
//  StockExample
//
//  Created by yundal on 12/9/26.
//

import UIKit
import SnapKit

final class WatchlistCardView: BaseView {
    
    private let sectionTitle = UILabel()
    private let seeAllIcon = UIImageView()
    private let cardStackView = UIStackView()
    
    private let nvdaCardView = StockVerticalCardView(
        ticker: "NVDA",
        name: "NVIDIA",
        price: "$893.97",
        changeRate: "+2.64%"
    )

    private let aaplCardView = StockVerticalCardView(
        ticker: "AAPL",
        name: "Apple",
        price: "$189.58",
        changeRate: "+0.76%"
    )

    private let msftCardView = StockVerticalCardView(
        ticker: "MSFT",
        name: "Microsoft",
        price: "$415.73",
        changeRate: "+1.29%"
    )
    
    override func setupHierachy() {
        addSubview(sectionTitle)
        addSubview(seeAllIcon)
        addSubview(cardStackView)
        cardStackView.addArrangedSubview(nvdaCardView)
        cardStackView.addArrangedSubview(aaplCardView)
        cardStackView.addArrangedSubview(msftCardView)
    }
    
    override func setupLayout() {
        sectionTitle.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.leading.equalToSuperview()
        }
        
        seeAllIcon.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.trailing.equalToSuperview()
        }
        
        cardStackView.snp.makeConstraints {
            $0.top.equalTo(sectionTitle.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalToSuperview().inset(8)
        }
    }
    
    override func setupUI() {
        
        sectionTitle.text = "Watchlist"
        sectionTitle.textColor = .white
        sectionTitle.font = .systemFont(ofSize: 24)
        
        seeAllIcon.image = UIImage(systemName: "chevron.right")
        seeAllIcon.tintColor = .systemBlue
        
        cardStackView.axis = .horizontal
        cardStackView.spacing = 12
        cardStackView.distribution = .fillEqually
    }
}


// MARK: 컴포넌트
class StockVerticalCardView: BaseView {
    
    private let ticker = UILabel()
    private let name = UILabel()
    private let price = UILabel()
    private let changeRate = UILabel()
    private let chartView = StockLineChartView()
    
    convenience init(ticker: String, name: String, price: String, changeRate: String) {
        self.init(frame: .zero)

        self.ticker.text = ticker
        self.name.text = name
        self.price.text = price
        self.changeRate.text = changeRate
    }
    
    override func setupHierachy() {
        addSubview(ticker)
        addSubview(name)
        addSubview(price)
        addSubview(changeRate)
        addSubview(chartView)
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
        layer.cornerRadius = 16
        layer.borderColor = UIColor.darkGray.cgColor
        layer.borderWidth = 1
        backgroundColor = UIColor(hex: 0x1B2630)
        
        ticker.textColor = .white
        ticker.font = .systemFont(ofSize: 18)
        
        name.textColor = .darkGray
        name.font = .systemFont(ofSize: 14)
        
        price.textColor = .white
        price.font = .systemFont(ofSize: 20)
        
        changeRate.textColor = .systemGreen
        
        chartView.configure(values: [24_320.0, 24_380, 24_355, 24_430, 24_395, 24_470, 24_445, 24_550, 24_512.38])
    }
}
