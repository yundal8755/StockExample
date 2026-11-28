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
