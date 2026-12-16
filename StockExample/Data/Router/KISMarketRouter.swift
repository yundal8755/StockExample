//
//  KISMarketRouter.swift
//  StockExample
//
//  Created by mac on 12/16/26.
//

import Alamofire

enum KISMarketRouter {
    /// 해외지수의 정규장 분봉과 현재 지수, 전일 대비, 당일 고가, 저가를 조회
    case indexIntraday(indexCode: String)

    /// 나스닥 거래소의 종목을 시가총액 순으로 조회
    case marketCapRanking
}

extension KISMarketRouter {
    var method: HTTPMethod { .get }

    var path: String {
        switch self {
        case .indexIntraday:
            return "/uapi/overseas-price/v1/quotations/inquire-time-indexchartprice"

        case .marketCapRanking:
            return "/uapi/overseas-stock/v1/ranking/market-cap"
        }
    }

    var transactionID: String {
        switch self {
        case .indexIntraday:
            return "FHKST03030200"

        case .marketCapRanking:
            return "HHDFS76350100"
        }
    }

    var parameters: [String: String] {
        switch self {
        case .indexIntraday(let indexCode):
            return [
                "FID_COND_MRKT_DIV_CODE": "N",
                "FID_INPUT_ISCD": indexCode,
                "FID_HOUR_CLS_CODE": "0",
                "FID_PW_DATA_INCU_YN": "N",
            ]

        case .marketCapRanking:
            return [
                "AUTH": "",
                "EXCD": "NAS",
                "VOL_RANG": "0",
                "KEYB": "",
                "CURR_GB": "1",
            ]
        }
    }

    var encoder: URLEncodedFormParameterEncoder { .default }
}
