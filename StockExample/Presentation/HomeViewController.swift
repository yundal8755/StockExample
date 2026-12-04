//
//  HomeViewController.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import RxCocoa
import RxSwift
import UIKit

final class HomeViewController: UIViewController {

    let homeView = HomeView()
    private let viewModel = HomeViewModel()
    private let disposeBag = DisposeBag()

    private let cellId = "NumberCell"

    override func loadView() {
        view = homeView
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        homeView.tableView.register(
            UITableViewCell.self,
            forCellReuseIdentifier: cellId
        )

        setupBind()
    }
}

// MARK: - Bind Logics

extension HomeViewController {

    private func setupBind() {
        let selectedRow = PublishRelay<Int>()

        let input = HomeViewModel.Input(
            selectedRow: selectedRow
        )

        let output = viewModel.transform(input: input)
        
        bindOutput(output)
        bindInput(input)
    }

    private func bindOutput(_ output: HomeViewModel.Output) {

        output.rows
            .bind(
                to: homeView.tableView.rx.items(
                    cellIdentifier: cellId,
                    cellType: UITableViewCell.self
                )
            ) { index, item, cell in
                var content = cell.defaultContentConfiguration()
                content.text = String(item)
                cell.contentConfiguration = content
                cell.backgroundColor = .red
            }
            .disposed(by: disposeBag)
    }

    private func bindInput(_ input: HomeViewModel.Input) {
        
        homeView.tableView.rx
            .itemSelected
            .map{ $0.row }
            .bind(to: input.selectedRow)
            .disposed(by: disposeBag)
        
//        homeView.tableView.rx
//            .modelSelected()
    }
}
