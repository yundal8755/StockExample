//
//  HomeViewModel.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import RxSwift
import RxRelay

final class HomeViewModel {
    private let repository = StockRepository()
    let disposeBag = DisposeBag()

    struct Input {}

    struct Output {
        let nasdaq100: Observable<Nasdaq100ResponseDTO.Summary>
    }

    func transform(input: Input) -> Output {
        let nasdaq100 = Single.create { [repository] in
            try await repository.fetchNasdaq100()
        }
        .asObservable()
        .observe(on: MainScheduler.instance)

        return Output(nasdaq100: nasdaq100)
    }
}
