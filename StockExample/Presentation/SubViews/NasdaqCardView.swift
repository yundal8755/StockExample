//
//  NasdaqCardView.swift
//  StockExample
//
//  Created by mac on 12/7/26.
//

import UIKit
import SnapKit

final class NasdaqCardView: BaseView {
    
    private let title = UILabel()
    private let value = UILabel()
    private let changePoints = UILabel()
    private let changePercent = UILabel()
    private let dividerHorizontal = UIView()
    private let dayHighText = UILabel()
    private let dayHighValue = UILabel()
    private let dayLowText = UILabel()
    private let dayLowValue = UILabel()
    private let dividerVertical = UIView()
    
    override func setupHierachy() {
        addSubview(title)
        addSubview(value)
        addSubview(changePoints)
        addSubview(changePercent)
        addSubview(dividerHorizontal)
        addSubview(dayHighText)
        addSubview(dayHighValue)
        addSubview(dividerVertical)
    }
    
    override func setupLayout() {
        
        title.snp.makeConstraints {
            $0.top.equalToSuperview().offset(8)
            $0.leading.equalTo(16)
        }
        
        value.snp.makeConstraints {
            $0.top.equalTo(title.snp.bottom).offset(8)
            $0.leading.equalTo(16)
        }
        
        changePoints.snp.makeConstraints {
            $0.top.equalTo(value.snp.bottom).offset(8)
            $0.leading.equalTo(16)
        }
        
        changePercent.snp.makeConstraints {
            $0.top.equalTo(value.snp.bottom).offset(8)
            $0.leading.equalTo(changePoints.snp.trailing).offset(8)
        }
        
        dividerHorizontal.snp.makeConstraints {
            $0.top.equalTo(changePercent.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(1)
        }
        
        dayHighText.snp.makeConstraints {
            $0.top.equalTo(dividerHorizontal).offset(16)
            $0.leading.equalTo(16)
        }
        
        dayHighValue.snp.makeConstraints {
            $0.top.equalTo(dayHighText.snp.bottom).offset(4)
            $0.leading.equalTo(16)
        }
        
        dividerVertical.snp.makeConstraints {
            $0.top.equalTo(dayHighText.snp.top)
            $0.bottom.equalTo(dayHighValue.snp.bottom)
            // centerX 적어야함 일단 퇴근
        }
    }
    
    override func setupUI() {
        backgroundColor = .blue
        layer.cornerRadius = 16
        layer.borderWidth = 1
        layer.borderColor = UIColor.separator.cgColor
        
        title.text = "Nasdaq 100"
        value.text = "24,512.38"
        value.font = .systemFont(ofSize: 32)
        changePoints.text = "+209.01"
        changePercent.text = "(+0.86%)"
        dividerHorizontal.backgroundColor = .separator
        dayHighText.text = "Day High"
        dayHighValue.text = "24,580.21"
    }
}
