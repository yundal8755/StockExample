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

enum DummyStocks {
    static func load() -> [StockListing] {
        [
            listing("AAPL", "Apple", price: "190.00", rate: "0.85"),
            listing("NVDA", "NVIDIA", price: "120.00", rate: "1.25"),
            listing("MSFT", "Microsoft", price: "415.50", rate: "-0.42"),
            listing("AMZN", "Amazon", price: "182.30", rate: "0.00"),
            listing("TSLA", "Tesla", price: "245.80", rate: "-1.60")
        ]
    }

    private static func listing(_ ticker: String, _ name: String, price: String, rate: String) -> StockListing {
        let stock = Stock(ticker, name)
        let quote = try? QuoteUpdate(ticker: ticker, price: price, rate: rate, source: .snapshot)
        return StockListing(stock: stock, quote: quote)
    }
}
