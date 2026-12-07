//
//  GreetSectionView.swift
//  StockExample
//
//  Created by yundal on 12/7/26.
//

import UIKit
import SnapKit

final class GreetSectionView: BaseView {

    private let greetMessage = UILabel()
    private let todayMessage = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)

        setupHierachy()
        setupLayout()
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierachy() {

        addSubview(greetMessage)
        addSubview(todayMessage)
    }

    override func setupLayout() {

        greetMessage.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.leading.equalToSuperview()
        }

        todayMessage.snp.makeConstraints {
            $0.top.equalTo(greetMessage.snp.bottom).offset(4)
            $0.leading.equalToSuperview()
            $0.bottom.equalToSuperview()
        }
    }

    override func setupUI() {

        greetMessage.text = "Good Morning!"
        greetMessage.textColor = .blue
        greetMessage.font = .systemFont(ofSize: 24)

        todayMessage.text = "Markets are up +0.86% today"
        todayMessage.textColor = .systemGray5
        todayMessage.font = .systemFont(ofSize: 18)
    }
}
