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

    func testRankingFiltersToIndexMembersInAPIRankOrder() throws {
        let ranking = [
            MarketCapEntry(symb: "OTHER", ename: nil, name: nil, last: "5", rate: "1"),
            MarketCapEntry(symb: "NVDA", ename: "NVIDIA", name: nil, last: "120", rate: "1"),
            MarketCapEntry(symb: "AAPL", ename: nil, name: "Apple", last: nil, rate: nil),
            MarketCapEntry(symb: "NVDA", ename: "Duplicate", name: nil, last: "5", rate: "2")
        ]
        let listing = StockRepository.listings(from: ranking, members: ["AAPL", "NVDA"])
        XCTAssertEqual(listing.map { $0.stock.ticker }, ["NVDA", "AAPL"])
        XCTAssertEqual(listing.map { $0.stock.name }, ["NVIDIA", "Apple"])
        XCTAssertEqual(listing.first?.quote?.price, 120)
        XCTAssertNil(listing.last?.quote)
    }

    func testMasterReadsOnlyNasdaq100Flag() {
        let master = Data("QAAPL      APPLE          CPR 111NASD501\r\nQOTHER     OTHER          CPR 101NASD501\nQTSM       TSM            CPR 011NYSE501".utf8)
        XCTAssertEqual(KISStockDirectory.members(in: master), ["AAPL"])
    }

    @MainActor func testCellStatesAndHeader() throws {
        let view = HomeView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        view.layoutIfNeeded()
        XCTAssertGreaterThan(view.tableView.frame.minY, view.homeAppBar.frame.maxY)
        let cell = StockQuoteCell(style: .default, reuseIdentifier: nil)
        let stock = Stock("AAPL", "Apple Inc.")
        for (raw, label) in [("1.42", "▲ +1.42%"), ("-0.31", "▼ -0.31%"), ("0", "0.00%")] {
            let quote = try QuoteUpdate(ticker: stock.ticker, price: "184.25", rate: raw, source: .snapshot)
            cell.configure(stock: stock, quote: quote)
            XCTAssertEqual(cell.accessibilityLabel, "Apple Inc., AAPL, $184.25, " + label)
        }
        cell.configure(stock: stock, quote: nil)
        XCTAssertEqual(cell.accessibilityLabel, "Apple Inc., AAPL, —, —")
    }
}
