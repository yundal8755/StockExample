//
//  StockLineChartView.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import DGCharts
import SnapKit
import UIKit

final class StockLineChartView: BaseView {
    private let chartView = LineChartView()

    override func setupHierachy() {
        addSubview(chartView)
    }

    override func setupLayout() {
        chartView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    override func setupUI() {
        isUserInteractionEnabled = false
        chartView.xAxis.enabled = false
        chartView.leftAxis.enabled = false
        chartView.rightAxis.enabled = false
        chartView.legend.enabled = false
        chartView.setViewPortOffsets(left: 2, top: 2, right: 2, bottom: 0)
    }

    func configure(values: [Double]) {
        let entries = values.enumerated().map { index, value in
            ChartDataEntry(x: Double(index), y: value)
        }

        let line = LineChartDataSet(entries: entries)
        line.setColor(.systemGreen)
        line.lineWidth = 2.5
        line.mode = .linear
        line.drawCirclesEnabled = false
        line.drawValuesEnabled = false

        let colors = [
            UIColor.systemGreen.withAlphaComponent(0.15).cgColor,
            UIColor.systemGreen.withAlphaComponent(1).cgColor,
        ]

        if let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors as CFArray,
            locations: [0, 1]
        ) {
            line.fill = LinearGradientFill(gradient: gradient, angle: 90)
            line.drawFilledEnabled = true
        }

        chartView.data = LineChartData(dataSet: line)
    }
}
