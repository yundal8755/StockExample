
nonisolated struct MockTopMoverService {
    func fetchTopMover() async throws -> [TopMoverCellModel] {
        try await Task.sleep(for: .milliseconds(300))

        return [
            TopMoverCellModel(ticker: "PLTR", price: "$27.41", changeRate: "+6.78%"),
            TopMoverCellModel(ticker: "AMD", price: "$184.33", changeRate: "+5.21%"),
            TopMoverCellModel(ticker: "SMCI", price: "$102.18", changeRate: "+4.96%"),
            TopMoverCellModel(ticker: "NVDA", price: "$893.97", changeRate: "+2.64%"),
        ]
    }
}
