//
//  HomeView.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import UIKit
import SnapKit

final class HomeView: BaseView {
    
    private let homeAppBar = HomeAppBar()
    private let scrollView = UIScrollView()
    private let greetSectionView = GreetSectionView()
    private let nasdaqCardView = NasdaqCardView()
    private let watchlistCardView = WatchlistCardView()
    private let topMoverCardView = TopMoverCardView()
    
    let tableView = UITableView(frame: .zero, style: .plain)
    
    override func setupHierachy() {
        addSubview(homeAppBar)
        addSubview(scrollView)
        scrollView.addSubview(greetSectionView)
        scrollView.addSubview(nasdaqCardView)
        scrollView.addSubview(watchlistCardView)
        scrollView.addSubview(topMoverCardView)
    }
    
    override func setupLayout() {
        
        directionalLayoutMargins = .init(top: 0, leading: 16, bottom: 0, trailing: 16)

        homeAppBar.snp.makeConstraints {
            $0.top.equalTo(safeAreaLayoutGuide.snp.top)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(50)
        }
        
        scrollView.snp.makeConstraints {
            $0.top.equalTo(homeAppBar.snp.bottom)
            $0.leading.trailing.equalTo(layoutMarginsGuide)
            $0.bottom.equalTo(safeAreaLayoutGuide.snp.bottom)
        }

        greetSectionView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(16)
            $0.leading.trailing.equalToSuperview()
        }
        
        // TODO: 12/09(수) contentLayoutGuide, frameLayoutGuide 학습하기
        // contentLayoutGuide: 카드의 왼쪽, 오른쪽을 각각 스크롤 콘텐츠의 왼쪽, 오른쪽에 맞춰라
        // frameLayoutGuide: 카드의 너비를 ScrollView의 보이는 너비와 같게 하라
        nasdaqCardView.snp.makeConstraints {
            $0.top.equalTo(greetSectionView.snp.bottom).offset(16)
            $0.leading.trailing.equalTo(scrollView.contentLayoutGuide)
            $0.width.equalTo(scrollView.frameLayoutGuide.snp.width)            
        }
        
        watchlistCardView.snp.makeConstraints {
            $0.top.equalTo(nasdaqCardView.snp.bottom).offset(32)
            $0.leading.trailing.equalTo(scrollView.contentLayoutGuide)
            $0.width.equalTo(scrollView.frameLayoutGuide.snp.width)
        }
        
        topMoverCardView.snp.makeConstraints {
            $0.top.equalTo(watchlistCardView.snp.bottom).offset(32)
            $0.leading.trailing.equalTo(scrollView.contentLayoutGuide)
            $0.width.equalTo(scrollView.frameLayoutGuide.snp.width)
        }
    }

    override func setupUI() {
        backgroundColor = UIColor(hex: 0x08111A)
    }
}
