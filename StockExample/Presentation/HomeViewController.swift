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
        
        bindOutput()
        viewModel.send(action: .viewDidLoad)
    }
}


// MARK: - Core Logics

extension HomeViewController {
    
    private func bindOutput() {

        let loading = UIActivityIndicatorView(style: .medium)
        loading.color = .lightGray
        homeView.tableView.backgroundView = loading
        loading.startAnimating()

        let output = viewModel.transform()

        output.rows
            .do(onNext: { _ in loading.stopAnimating() })
            .bind(to: homeView.tableView.rx.items(
                cellIdentifier: StockQuoteCell.reuseID,
                cellType: StockQuoteCell.self
            )) { _, row, cell in
                cell.configure(stock: row.stock, quote: row.quote)
            }
            .disposed(by: disposeBag)

        output.errorMessage
            .take(1)
            .subscribe(onNext: { [weak self] message in
                loading.stopAnimating()
                let alert = UIAlertController(title: "시세 연결", message: message, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "확인", style: .default))
                self?.present(alert, animated: true)
            })
            .disposed(by: disposeBag)
    }
}
