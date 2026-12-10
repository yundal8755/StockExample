//
//  GreetSectionHeaderView.swift
//  StockExample
//
//  Created by mac on 12/10/26.
//

import UIKit
import SnapKit

final class GreetSectionHeaderView: BaseCollectionReusableView {

    static let id = "GreetSectionHeader"

    private let greetMessage = UILabel()
    private let todayMessage = UILabel()

    override func setupHierachy() {

        addSubview(greetMessage)
        addSubview(todayMessage)
    }

    override func setupLayout() {

        greetMessage.snp.makeConstraints {
            $0.top.equalToSuperview().inset(16)
            $0.leading.equalToSuperview()
        }

        todayMessage.snp.makeConstraints {
            $0.top.equalTo(greetMessage.snp.bottom).offset(4)
            $0.leading.equalToSuperview()
            $0.bottom.equalToSuperview().inset(16)
        }
    }

    override func setupUI() {

        greetMessage.text = "Good Morning!"
        greetMessage.textColor = .white
        greetMessage.font = .systemFont(ofSize: 24)

        todayMessage.text = "Markets are up +0.86% today"
        todayMessage.textColor = .darkGray
        todayMessage.font = .systemFont(ofSize: 18)
    }
}
