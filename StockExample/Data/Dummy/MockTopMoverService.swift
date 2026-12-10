nonisolated struct TopMoverSectionModel: Hashable, Sendable {
    let ticker: String
    let price: String
    let changeRate: String
}

nonisolated struct MockTopMoverService {
    func fetchTopMover() async throws -> [TopMoverSectionModel] {
        try await Task.sleep(for: .milliseconds(300))

        return [
            TopMoverSectionModel(ticker: "PLTR", price: "$27.41", changeRate: "+6.78%"),
            TopMoverSectionModel(ticker: "AMD", price: "$184.33", changeRate: "+5.21%"),
            TopMoverSectionModel(ticker: "SMCI", price: "$102.18", changeRate: "+4.96%"),
            TopMoverSectionModel(ticker: "NVDA", price: "$893.97", changeRate: "+2.64%"),
        ]
    }
}
