nonisolated struct WatchListSectionModel: Hashable, Sendable {
    let ticker: String
    let name: String
    let price: String
    let changeRate: String
    let chartValues: [Double]
}

nonisolated struct MockWatchlistService {
    func fetchWatchlist() async throws -> [WatchListSectionModel] {
        try await Task.sleep(for: .milliseconds(300))

        return [
            WatchListSectionModel(
                ticker: "NVDA",
                name: "NVIDIA",
                price: "$893.97",
                changeRate: "+2.64%",
                chartValues: [870, 875, 873, 884, 881, 893.97]
            ),
            WatchListSectionModel(
                ticker: "AAPL",
                name: "Apple",
                price: "$189.58",
                changeRate: "+0.76%",
                chartValues: [187.9, 188.4, 188.2, 189.1, 188.7, 189.58]
            ),
            WatchListSectionModel(
                ticker: "MSFT",
                name: "Microsoft",
                price: "$415.73",
                changeRate: "+1.29%",
                chartValues: [410.4, 411.2, 411.1, 413.8, 414.6, 415.73]
            ),
        ]
    }
}
