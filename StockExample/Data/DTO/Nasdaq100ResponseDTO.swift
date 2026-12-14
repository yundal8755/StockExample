nonisolated struct Nasdaq100ResponseDTO: Decodable, Sendable {
    let resultCode: String
    let messageCode: String?
    let message: String?
    let summary: Summary?
    let minutes: [Minute]?

    private enum CodingKeys: String, CodingKey {
        case resultCode = "rt_cd"
        case messageCode = "msg_cd"
        case message = "msg1"
        case summary = "output1"
        case minutes = "output2"
    }

    struct Summary: Decodable, Sendable {
        let currentIndex: String?
        let changePoints: String?
        let changeSign: String?
        let changePercent: String?
        let dayHigh: String?
        let dayLow: String?

        private enum CodingKeys: String, CodingKey {
            case currentIndex = "ovrs_nmix_prpr"
            case changePoints = "ovrs_nmix_prdy_vrss"
            case changeSign = "prdy_vrss_sign"
            case changePercent = "prdy_ctrt"
            case dayHigh = "ovrs_prod_hgpr"
            case dayLow = "ovrs_prod_lwpr"
        }
    }

    struct Minute: Decodable, Sendable {
        let tradingDate: String?
        let time: String?
        let indexValue: String?

        private enum CodingKeys: String, CodingKey {
            case tradingDate = "stck_bsop_date"
            case time = "stck_cntg_hour"
            case indexValue = "optn_prpr"
        }
    }
}
