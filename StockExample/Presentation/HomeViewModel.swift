//
//  HomeViewModel.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import RxSwift

final class HomeViewModel {
    enum HomeAction {
        case viewDidLoad
    }

    struct HomeOutput {
        let rows: Observable<[StockListing]>
    }

    private let actions = PublishSubject<HomeAction>()

    func send(_ action: HomeAction) {
        actions.onNext(action)
    }

    // Observable을 만들어 VC의 bindOutput()으로 전달
    func transform() -> HomeOutput {
        let rows = actions
            .map { action in
                switch action {
                case .viewDidLoad:
                    return DummyStocks.load()
                }
            }

        return HomeOutput(rows: rows)
    }
}
