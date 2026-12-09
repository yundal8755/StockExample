//
//  WatchlistCardView.swift
//  StockExample
//
//  Created by yundal on 12/9/26.
//

import UIKit
import SnapKit

class WatchlistCardView: BaseView {
    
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
    }
    
    override func setupLayout() {
        ticker.snp.makeConstraints {
            $0.top.equalToSuperview().offset(4)
            $0.leading.equalToSuperview().offset(4)
        }
        
        name.snp.makeConstraints {
            $0.top.equalTo(ticker.snp.bottom).offset(2)
            $0.leading.equalToSuperview().offset(4)
        }
        
        price.snp.makeConstraints {
            $0.top.equalTo(name.snp.bottom).offset(2)
            $0.leading.equalToSuperview().offset(4)
        }
        
        changeRate.snp.makeConstraints {
            $0.top.equalTo(price.snp.bottom).offset(2)
            $0.leading.equalToSuperview().offset(4)
            $0.bottom.equalToSuperview().inset(4)
        }
    }
    
    override func setupUI() {
        layer.cornerRadius = 16
        layer.borderColor = UIColor.darkGray.cgColor
        backgroundColor = UIColor(hex: 0x1B2630)
        
        ticker.textColor = .white
        name.textColor = .white
        price.textColor = .white
        changeRate.textColor = .white
    }
}
