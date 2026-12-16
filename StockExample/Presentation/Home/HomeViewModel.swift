//
//  HomeViewModel.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import Alamofire
import RxSwift

final class HomeViewModel {
    private let service = KISService()
    let disposeBag = DisposeBag()

    struct Input {
        let viewDidLoad: Observable<Void>
    }

    struct Output {
        let nasdaq100: Observable<Nasdaq100ResponseDTO.Summary>
    }

    func transform(input: Input) -> Output {
        let service = service

        let nasdaq100 = input.viewDidLoad.flatMapLatest {
            Single<Nasdaq100ResponseDTO.Summary>.create(work: {
                let route = KISMarketRouter.indexIntraday(indexCode: "NDX")
                let headers = try await service.authenticatedHeaders(
                    transactionID: route.transactionID
                )

                let response = try await AF.request(
                    service.baseURL + route.path,
                    method: route.method,
                    parameters: route.parameters,
                    encoder: route.encoder,
                    headers: headers
                )
                .validate()
                .serializingDecodable(
                    Nasdaq100ResponseDTO.self,
                    automaticallyCancelling: true
                )
                .value

                guard response.resultCode == "0" else {
                    throw KISError.rejected(
                        response.message ?? "나스닥 100 지수 조회에 실패했습니다."
                    )
                }

                guard let summary = response.summary else {
                    throw KISError.rejected("나스닥 100 지수 요약 정보가 없습니다.")
                }

                return summary
            })
        }

        return Output(nasdaq100: nasdaq100)
    }
}
