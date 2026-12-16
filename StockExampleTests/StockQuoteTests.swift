import XCTest
@testable import StockExample

final class StockQuoteTests: XCTestCase {
    func testMissingLocalKeysFailBeforeNetworking() async {
        do {
            _ = try await KISService(credentialsURL: nil).accessToken()
            XCTFail("Expected missing credentials")
        } catch KISError.missing(let names) {
            XCTAssertEqual(names, ["KIS_APP_KEY", "KIS_APP_SECRET"])
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testTradeBatchAndInvalidCount() throws {
        func record(_ ticker: String, _ price: String, _ rate: String) -> String {
            var fields = Array(repeating: "", count: 26)
            fields[1] = ticker
            fields[11] = price
            fields[14] = rate
            return fields.joined(separator: "^")
        }
        let data = [record("NVDA", "184.25", "1.42"), record("TSM", "193.45", "-0.31")].joined(separator: "^")
        let quotes = try KISQuoteSocket.trades("0|HDFSCNT0|002|" + data)
        XCTAssertEqual(quotes.map(\.ticker), ["NVDA", "TSM"])
        XCTAssertEqual(quotes.map(\.price), [184.25, 193.45])
        XCTAssertEqual(quotes.map(\.changePercent), [1.42, -0.31])
        XCTAssertThrowsError(try KISQuoteSocket.trades("0|HDFSCNT0|003|" + data))
    }

    func testMasterReadsOnlyNasdaq100Flag() {
        let master = Data("QAAPL      APPLE          CPR 111NASD501\r\nQOTHER     OTHER          CPR 101NASD501\nQTSM       TSM            CPR 011NYSE501".utf8)
        XCTAssertEqual(KISStockDirectory.members(in: master), ["AAPL"])
    }

    func testHomeMarketMocksProvideItemsInDisplayOrder() async throws {
        async let watchlist = MockWatchlistService().fetchWatchlist()
        async let topMover = MockTopMoverService().fetchTopMover()
        let (watchlistItems, topMoverItems) = try await (watchlist, topMover)

        XCTAssertEqual(watchlistItems.map(\.ticker), ["NVDA", "AAPL", "MSFT"])
        XCTAssertEqual(topMoverItems.map(\.ticker), ["PLTR", "AMD", "SMCI", "NVDA"])
    }
}
