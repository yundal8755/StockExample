//
//  SectionTitleHeaderView.swift
//  StockExample
//
//  Created by mac on 12/10/26.
//

import UIKit
import SnapKit

final class SectionTitleHeaderView: BaseCollectionReusableView {
    static let id = "SectionTitleHeader"

    private let titleLabel = UILabel()
    private let trailingContainer = UIView()

    override func setupHierachy() {
        addSubview(titleLabel)
        addSubview(trailingContainer)
    }

    override func setupLayout() {
        titleLabel.snp.makeConstraints {
            $0.top.leading.equalToSuperview()
            $0.trailing.lessThanOrEqualTo(trailingContainer.snp.leading).offset(-8)
        }
        trailingContainer.snp.makeConstraints {
            $0.centerY.equalTo(titleLabel)
            $0.trailing.equalToSuperview()
        }
    }

    override func setupUI() {
        titleLabel.font = .systemFont(ofSize: 24)
        titleLabel.textColor = .white
    }

    func configure(title: String, trailingView: UIView) {
        titleLabel.text = title

        guard trailingView.superview !== trailingContainer else { return }
        trailingContainer.subviews.first?.removeFromSuperview()
        trailingContainer.addSubview(trailingView)
        trailingView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        trailingContainer.subviews.first?.removeFromSuperview()
    }
}
