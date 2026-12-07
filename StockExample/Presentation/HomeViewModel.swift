//
//  HomeViewModel.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import RxSwift
import RxRelay

final class HomeViewModel {
    let disposeBag = DisposeBag()
    
    struct Input {
        let selectedRow: PublishRelay<Int>
    }

    struct Output {
        let rows: Observable<[Int]>
    }

    func transform(input: Input) -> Output {
        let rows = BehaviorRelay(value: [1,2,3,4])
        
        input.selectedRow
            .subscribe { hi in
                //
                print(hi)
//                hi + hi
            }
            .disposed(by: disposeBag)

        return Output(rows: rows.asObservable())
    }
}
