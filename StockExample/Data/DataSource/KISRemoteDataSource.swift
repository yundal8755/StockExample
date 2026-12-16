//
//  KISRemoteDataSource.swift
//  StockExample
//
//  Created by yundal on 12/16/26.
//

import Alamofire

final class KISRemoteDataSource: Sendable {
    private let service: KISService

    init(service: KISService = KISService()) {
        self.service = service
    }



    // 홈에서 Nasdaq100 정보 불러옴
    func fetchNasdaq100(indexCode: String) async throws -> Nasdaq100ResponseDTO.Summary {
        let headers = try await service.authenticatedHeaders(transactionID: "FHKST03030200")
        let path = "/uapi/overseas-price/v1/quotations/inquire-time-indexchartprice"
        let parameters = [
            "FID_COND_MRKT_DIV_CODE": "N",
            "FID_INPUT_ISCD": indexCode,
            "FID_HOUR_CLS_CODE": "0",
            "FID_PW_DATA_INCU_YN": "N",
        ]

        let response = try await AF.request(
            service.baseURL + path,
            method: .get,
            parameters: parameters,
            encoder: URLEncodedFormParameterEncoder.default,
            headers: headers
        )
        .validate()
        .serializingDecodable(Nasdaq100ResponseDTO.self)
        .value

        guard response.resultCode == "0" else {
            throw KISError.rejected(response.message ?? "나스닥 100 지수 조회에 실패했습니다.")
        }

        guard let summary = response.summary else {
            throw KISError.rejected("나스닥 100 지수 요약 정보가 없습니다.")
        }

        return summary
    }
}
