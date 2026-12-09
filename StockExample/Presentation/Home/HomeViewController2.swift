//
//  HomeViewController2.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import UIKit

final class HomeViewController2: UIViewController {
    
    override func loadView() {
        view = HomeView2()
    }
    
    override func viewDidLoad() {
        
        
    }
}


// MARK: - Section & Item
// TODO: 12/09(수) section enum에 아래 프로토콜이 필요한 이유 학습하기
// Sendable
enum HomeSection: Hashable, Sendable, CaseIterable {
    case firstSection
    case secondSection
}

enum HomeItem: Hashable, Sendable, Equatable {
    case firstSection(WatchListSectionModel)
    case secondSection(TopMoversSectionModel)
}
