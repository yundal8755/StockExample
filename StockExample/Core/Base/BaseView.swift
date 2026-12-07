//
//  BaseView.swift
//  StockExample
//
//  Created by mac on 12/7/26.
//

import UIKit

protocol BaseViewProtocol: UIView {
    func setupHierachy()
    func setupLayout()
    func setupUI()
}

class BaseView: UIView, BaseViewProtocol {
    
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
