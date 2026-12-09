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
    
    private let chartView = StockLineChartView()
    
    override func setupHierachy() {
        addSubview(title)
        addSubview(value)
        addSubview(changePoints)
        addSubview(changePercent)
        addSubview(dividerHorizontal)
        addSubview(dayHighText)
        addSubview(dayHighValue)
        addSubview(dividerVertical)
        addSubview(dayLowText)
        addSubview(dayLowValue)
        
        addSubview(chartView)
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
        
        chartView.snp.makeConstraints {
            $0.top.equalTo(title.snp.top)
            $0.leading.equalTo(changePercent.snp.trailing).offset(24)
            $0.trailing.equalToSuperview().inset(16)
            $0.bottom.equalTo(dividerHorizontal.snp.top).offset(-8)
        }
        
        dividerHorizontal.snp.makeConstraints {
            $0.top.equalTo(changePercent.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(0.5)
        }
        
        dayHighText.snp.makeConstraints {
            $0.top.equalTo(dividerHorizontal).offset(16)
            $0.leading.equalTo(16)
        }
        
        dayHighValue.snp.makeConstraints {
            $0.top.equalTo(dayHighText.snp.bottom).offset(4)
            $0.leading.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview().inset(16)
        }
        
        dividerVertical.snp.makeConstraints {
            $0.top.equalTo(dayHighText.snp.top)
            $0.bottom.equalTo(dayHighValue.snp.bottom)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(0.5)
        }
        
        dayLowText.snp.makeConstraints {
            $0.top.equalTo(dividerHorizontal).offset(16)
            $0.trailing.equalToSuperview().inset(16)
        }
        
        dayLowValue.snp.makeConstraints {
            $0.top.equalTo(dayLowText.snp.bottom).offset(4)
            $0.trailing.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview().inset(16)
        }
    }
    
    override func setupUI() {
        backgroundColor = UIColor(hex: 0x1B2630)
        layer.cornerRadius = 16
        layer.borderWidth = 1
        layer.borderColor = UIColor.darkGray.cgColor
        
        title.text = "Nasdaq 100"
        title.textColor = .white
        
        value.text = "24,512.38"
        value.textColor = .white
        value.font = .systemFont(ofSize: 32)
        
        changePoints.text = "+209.01"
        changePoints.textColor = .systemGreen
        changePercent.text = "(+0.86%)"
        changePercent.textColor = .systemGreen
        
        dividerHorizontal.backgroundColor = .darkGray
        
        dayHighText.text = "Day High"
        dayHighText.textColor = .white
        dayHighValue.text = "24,580.21"
        dayHighValue.textColor = .systemGreen
        
        dividerVertical.backgroundColor = .darkGray
        
        dayLowText.text = "Day Low"
        dayLowText.textColor = .white
        dayLowValue.text = "24,100.20"
        dayLowValue.textColor = .systemGreen
        
        chartView.configure(values: [24_320.0, 24_380, 24_355, 24_430, 24_395, 24_470, 24_445, 24_550, 24_512.38])
    }
}
