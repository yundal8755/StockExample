import Foundation
import Network
import OSLog

struct KISQuoteSocket {

    static func trades(_ frame: String) throws -> [QuoteUpdate] {
        let parts = frame.split(
            separator: "|",
            maxSplits: 3,
            omittingEmptySubsequences: false
        )
        guard parts.count == 4, parts[0] == "0", parts[1] == "HDFSCNT0",
            let count = Int(parts[2]), count > 0
        else { throw KISError.invalidFrame }
        let fields = parts[3].split(
            separator: "^",
            omittingEmptySubsequences: false
        )
        let width = 26
        guard fields.count % width == 0, fields.count / width == count else {
            throw KISError.invalidFrame
        }
        return try (0..<count).map { index in
            let offset = index * width
            return try QuoteUpdate(
                ticker: String(fields[offset + 1]),
                price: String(fields[offset + 11]),
                rate: String(fields[offset + 14]),
                source: .trade
            )
        }
    }

    private struct Control: Decodable {
        struct Header: Decodable {
            let tr_id: String
            let tr_key: String?
        }
        struct Body: Decodable {
            let rt_cd: String
            let msg_cd: String?
            let msg1: String?

            var rejection: String {
                if msg_cd == "OPSP0011" {
                    return "KIS가 실시간 접속키를 거부했습니다. (OPSP0011)"
                }
                if let msg_cd,
                    msg_cd.range(
                        of: "^[A-Z0-9]{1,12}$",
                        options: .regularExpression
                    ) != nil
                {
                    return "KIS가 실시간 구독을 거부했습니다. (\(msg_cd))"
                }
                return "KIS가 실시간 구독을 거부했습니다."
            }
        }
        let header: Header
        let body: Body?
    }
}
