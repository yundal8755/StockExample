//
//  BaseCollectionReusableView.swift
//  StockExample
//
//  Created by mac on 12/10/26.
//

import UIKit

class BaseCollectionReusableView: UICollectionReusableView, BaseViewProtocol {
    override init(frame: CGRect) {
        super.init(frame: frame)

        setupHierachy()
        setupLayout()
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setupHierachy() {}
    func setupLayout() {}
    func setupUI() {}
}
