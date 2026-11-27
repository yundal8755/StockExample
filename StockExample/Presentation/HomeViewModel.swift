//
//  HomeViewModel.swift
//  StockExample
//
//  Created by mac on 11/26/26.
//

import Foundation
import RxSwift

// MARK: - Action & Output
enum Action {
    case viewDidLoad
}

struct Output {
    let rows: Observable<[HomeViewModel.Row]>
    let errorMessage: Observable<String>
}


// MARK: - ViewModel
final class HomeViewModel {

    struct Row {
        let stock: Stock
        let quote: QuoteUpdate?
    }

    private let repository = StockRepository()
    private let actions = PublishSubject<Action>()

    func send(action: Action) {
        switch action {
        case .viewDidLoad:
            actions.onNext(action)
        }
    }

    func transform() -> Output {
        let events = actions
            .take(1)
            .flatMap { [repository] _ in repository.marketEvents() }
            .observe(on: MainScheduler.asyncInstance)
            .materialize()
            .share()

        let rows = events.compactMap { $0.element }
            .scan([Row]()) { rows, event in
                switch event {
                case .listing(let listing):
                    return listing.map { Row(stock: $0.stock, quote: $0.quote) }

                case .trade(let update):
                    return rows.map { row in
                        row.stock.ticker == update.ticker ? Row(stock: row.stock, quote: update) : row
                    }
                }
            }

        let errorMessage = events.compactMap { event -> String? in
            guard let error = event.error else { return nil }

            if let kisError = error as? KISError {
                switch kisError {
                case .missing, .authentication, .rejected, .invalidFrame, .realtimeSessionOccupied: return kisError.localizedDescription
                default: break
                }
            }

            if let socketError = error as? KISQuoteSocket.TransportFailure {
                return socketError.localizedDescription
            }

            if let urlError = error as? URLError {
                return "KIS 연결이 끊겼습니다. (\(urlError.errorCode))"
            }

            let networkError = error as NSError

            if networkError.domain == NSPOSIXErrorDomain {
                return "KIS 실시간 연결이 끊겼습니다. (\(networkError.code))"
            }

            return "KIS 시세를 불러오지 못했습니다."
        }

        return Output(rows: rows, errorMessage: errorMessage)
    }
}
