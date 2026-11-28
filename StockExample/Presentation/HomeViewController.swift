//
//  HomeViewController.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import UIKit
import RxSwift
import RxCocoa

final class HomeViewController: UIViewController {

    let homeView = HomeView()
    private let viewModel = HomeViewModel()
    private let disposeBag = DisposeBag()

    override func loadView() {
        view = homeView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        bindInput()
        bindOutput()
        viewModel.send(.viewDidLoad)
    }
}


// MARK: - Core Logics

extension HomeViewController {
    
    private func bindInput() {}

    private func bindOutput() {
        // 구독 전. 스트림이 구성된거임
        let output = viewModel.transform()

        output.rows
            // bind - 구독 시작 (액션을 기다리는중)
            // .send() 통해서 값 받을 수 있음
            .bind(to: homeView.tableView.rx.items(
                cellIdentifier: StockQuoteCell.reuseID,
                cellType: StockQuoteCell.self
            )) { _, row, cell in
                cell.configure(stock: row.stock, quote: row.quote)
            }
            .disposed(by: disposeBag)
    }
}
