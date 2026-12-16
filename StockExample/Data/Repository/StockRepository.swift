import Foundation
import RxSwift

struct Stock: Equatable, Sendable {
    let ticker: String
    let name: String
    let exchange: String

    init(_ ticker: String, _ name: String, _ exchange: String = "NAS") {
        self.ticker = ticker
        self.name = name
        self.exchange = exchange
    }
}

struct QuoteUpdate: Equatable, Sendable {
    enum Source: Sendable { case snapshot, trade }
    let ticker: String
    let price: Decimal
    let changePercent: Decimal
    let source: Source

    init(ticker: String, price: String, rate: String, source: Source) throws {
        let locale = Locale(identifier: "en_US_POSIX")
        guard let price = Decimal(string: price, locale: locale),
            let rate = Decimal(string: rate, locale: locale)
        else {
            throw KISError.invalidQuote(ticker)
        }
        self.ticker = ticker
        self.price = price
        self.changePercent = rate
        self.source = source
    }
}

struct StockListing: Sendable {
    let stock: Stock
    let quote: QuoteUpdate?
}

enum MarketEvent: Sendable {
    case listing([StockListing])
    case trade(QuoteUpdate)
}


// MARK: - Repository

final class StockRepository: Sendable {
    private let remoteDataSource = KISRemoteDataSource()

    func fetchNasdaq100() async throws -> Nasdaq100ResponseDTO.Summary {
        try await remoteDataSource.fetchNasdaq100(indexCode: "NDX")
    }

    /* 홈 더미 모드에서 실시간 데이터 연결을 일시 중지합니다.
    private let service = KISService()

    func marketEvents() -> Observable<MarketEvent> {
        let service = service
        return Observable.deferred {
            AsyncThrowingStream<MarketEvent, Error> { continuation in
                let task = Task {
                    do {
                        let members = try await KISStockDirectory.nasdaq100()
                        let token = try await service.accessToken()
                        let ranking = try await service.marketCapRanking(
                            token: token
                        )
                        let listing = Self.listings(
                            from: ranking,
                            members: members
                        )
                        guard !listing.isEmpty else {
                            throw KISError.rejected(
                                "시가총액 순위에서 나스닥 100 종목을 찾지 못했습니다."
                            )
                        }
                        continuation.yield(.listing(listing))

                        try Task.checkCancellation()
                        let key = try await service.approvalKey()
                        try await KISQuoteSocket().receive(
                            stocks: listing.map(\.stock),
                            key: key
                        ) {
                            continuation.yield(.trade($0))
                        }
                        continuation.finish()
                    } catch {
                        continuation.finish(throwing: error)
                    }
                }
                continuation.onTermination = { _ in task.cancel() }
            }.asObservable()
        }.share(scope: .whileConnected)
    }
    */

    static func listings(from ranking: [MarketCapEntry], members: Set<String>)
        -> [StockListing]
    {
        var seen = Set<String>()
        var listings: [StockListing] = []
        for entry in ranking {
            let ticker = entry.symb.trimmingCharacters(in: .whitespaces)
            guard members.contains(ticker), seen.insert(ticker).inserted else {
                continue
            }
            let name =
                [entry.ename, entry.name].compactMap {
                    $0?.trimmingCharacters(in: .whitespaces)
                }
                .first { !$0.isEmpty } ?? ticker
            let quote = try? QuoteUpdate(
                ticker: ticker,
                price: entry.last ?? "",
                rate: entry.rate ?? "",
                source: .snapshot
            )
            listings.append(
                StockListing(stock: Stock(ticker, name), quote: quote)
            )
            if listings.count == 10 { break }
        }
        return listings
    }
}
