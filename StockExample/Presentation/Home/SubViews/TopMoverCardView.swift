//
//  TopMoverCardView.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import UIKit
import SnapKit

final class TopMoverCardView: BaseView {

    private let sectionTitle = UILabel()
    private let filterBtn = UIButton(type: .system)
    private let pltrCardView = StockHorizontalCardView(
        ticker: "PLTR",
        price: "$27.41",
        changeRate: "+6.78%"
    )
    private let amdCardView = StockHorizontalCardView(
        ticker: "AMD",
        price: "$184.33",
        changeRate: "+5.21%"
    )
    private let smciCardView = StockHorizontalCardView(
        ticker: "SMCI",
        price: "$102.18",
        changeRate: "+4.96%"
    )
    private let nvdaCardView = StockHorizontalCardView(
        ticker: "NVDA",
        price: "$893.97",
        changeRate: "+2.64%"
    )
    private let horizontalFirstStackView = UIStackView()
    private let horizontalSecondStackView = UIStackView()

    override func setupHierachy() {
        addSubview(sectionTitle)
        addSubview(filterBtn)
        addSubview(horizontalFirstStackView)
        addSubview(horizontalSecondStackView)
        horizontalFirstStackView.addArrangedSubview(pltrCardView)
        horizontalFirstStackView.addArrangedSubview(amdCardView)
        horizontalSecondStackView.addArrangedSubview(smciCardView)
        horizontalSecondStackView.addArrangedSubview(nvdaCardView)
    }

    override func setupLayout() {
        
        sectionTitle.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.leading.equalToSuperview()
        }

        filterBtn.snp.makeConstraints {
            $0.centerY.equalTo(sectionTitle.snp.centerY)
            $0.trailing.equalToSuperview()
        }
        
        pltrCardView.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.leading.equalToSuperview()
        }
        
        amdCardView.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.trailing.equalToSuperview()
        }
        
        horizontalFirstStackView.snp.makeConstraints {
            $0.top.equalTo(sectionTitle.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview()
        }
        
        smciCardView.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.leading.equalToSuperview()
        }
        
        nvdaCardView.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.trailing.equalToSuperview()
        }
        
        horizontalSecondStackView.snp.makeConstraints {
            $0.top.equalTo(horizontalFirstStackView.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview()
        }
    }

    override func setupUI() {
        
        sectionTitle.text = "Top Movers"
        sectionTitle.textColor = .white
        sectionTitle.font = .systemFont(ofSize: 24)
        
        horizontalFirstStackView.axis = .horizontal
        horizontalFirstStackView.spacing = 8
        horizontalFirstStackView.distribution = .fillEqually
        
        horizontalSecondStackView.axis = .horizontal
        horizontalSecondStackView.spacing = 8
        horizontalSecondStackView.distribution = .fillEqually
        
        setupFilterBtn()
    }
    
    // TODO: 12/09(수) filterBtn 이거 다시 학습하기
    func setupFilterBtn() {
        
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: "chevron.down")
        config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(
            pointSize: 10,
            weight: .medium
        )
        config.imagePlacement = .trailing
        config.imagePadding = 6
        config.contentInsets = .zero
        config.baseForegroundColor = .lightGray
        config.indicator = .none
        filterBtn.configuration = config

        filterBtn.menu = UIMenu(options: .singleSelection, children: [
            UIAction(title: "Today", state: .on) { _ in },
            UIAction(title: "This Week") { _ in },
            UIAction(title: "This Month") { _ in }
        ])

        filterBtn.showsMenuAsPrimaryAction = true
        filterBtn.changesSelectionAsPrimaryAction = true
    }
}


// MARK: 컴포넌트
final class StockHorizontalCardView: BaseView {

    private let updownAsset = UIImageView()
    private let ticker = UILabel()
    private let price = UILabel()
    private let changeRate = UILabel()

    convenience init(ticker: String, price: String, changeRate: String, ) {
        self.init(frame: .zero)

        self.ticker.text = ticker
        self.price.text = price
        self.changeRate.text = changeRate
    }

    override func setupHierachy() {
        addSubview(updownAsset)
        addSubview(ticker)
        addSubview(price)
        addSubview(changeRate)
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
        backgroundColor = UIColor(hex: 0x1B2630)
        
        layer.borderColor = UIColor.darkGray.cgColor
        layer.borderWidth = 1
        layer.cornerRadius = 16
        
        ticker.textColor = .white
        price.textColor = .darkGray
        changeRate.textColor = .systemGreen
        
        updownAsset.image = UIImage(systemName: "arrow.up")
        updownAsset.tintColor = .systemGreen
    }
}
