import Alamofire
import CryptoKit
import Foundation
import Security

enum KISError: LocalizedError {
    case missing([String])
    case invalidQuote(String)
    case rejected(String)
    case invalidFrame
    case authentication(status: Int, code: String?)
    case realtimeSessionOccupied
    var errorDescription: String? {
        switch self {
        case .missing(let keys):
            return "로컬 .env 설정 필요: " + keys.joined(separator: ", ")

        case .invalidQuote(let ticker):
            return "시세 숫자를 읽을 수 없습니다: " + ticker

        case .rejected(let message): return message

        case .authentication(_, "EGW00133"):
            return "KIS 토큰 발급 제한이 계속되고 있습니다. 잠시 후 다시 시도해 주세요."

        case .authentication(let status, let code):
            return code.map { "KIS 인증 오류 (\($0), HTTP \(status))" }
                ?? "KIS 인증 오류 (HTTP \(status))"

        case .realtimeSessionOccupied:
            return
                "같은 KIS 앱키의 실시간 연결이 이미 사용 중입니다. 기존 연결을 종료한 뒤 다시 연결해 주세요. (OPSP8996)"

        case .invalidFrame: return "KIS 체결 메시지 형식을 확인하세요."
        }
    }
}

actor KISService {
    let baseURL = "https://openapi.koreainvestment.com:9443"

    private let credentialsURL: URL?

    init(
        credentialsURL: URL? = Bundle.main.url(
            forResource: "KISLocal",
            withExtension: "env"
        )
    ) {
        self.credentialsURL = credentialsURL
    }

    private func credentials() throws -> (key: String, secret: String) {
        var values: [String: String] = [:]
        if let url = credentialsURL {
            for line in try String(contentsOf: url, encoding: .utf8).split(
                whereSeparator: \.isNewline
            ) {
                let pair = line.split(
                    separator: "=",
                    maxSplits: 1,
                    omittingEmptySubsequences: false
                )
                if pair.count == 2 {
                    values[String(pair[0])] = pair[1].trimmingCharacters(
                        in: .whitespaces
                    )
                }
            }
        }
        let missing = ["KIS_APP_KEY", "KIS_APP_SECRET"].filter {
            values[$0, default: ""].isEmpty
        }
        guard missing.isEmpty else { throw KISError.missing(missing) }
        return (values["KIS_APP_KEY"]!, values["KIS_APP_SECRET"]!)
    }

    func accessToken() async throws -> String {
        let keys = try credentials()
        let fingerprint = SHA256.hash(
            data: Data("\(baseURL)\n\(keys.key)\n\(keys.secret)".utf8)
        )
        .map { String(format: "%02x", Int($0)) }.joined()
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String:
                (Bundle.main.bundleIdentifier ?? "StockExample")
                + ".kis-access-token",
            kSecAttrAccount as String: fingerprint,
        ]
        if let cached = readToken(query: query), cached.expires > Date() {
            return cached.value
        }

        let body = ["appkey": keys.key, "appsecret": keys.secret]
        let response: Token
        do {
            response = try await post("/oauth2/tokenP", body)
        } catch KISError.authentication(_, "EGW00133") {
            try await Task.sleep(for: .seconds(60))
            if let cached = readToken(query: query), cached.expires > Date() {
                return cached.value
            }
            response = try await post("/oauth2/tokenP", body)
        }

        let token = response.cached()
        saveToken(token, query: query)
        return token.value
    }

    private func readToken(query: [String: Any]) -> CachedToken? {
        var lookup = query
        lookup[kSecReturnData as String] = true
        lookup[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        guard
            SecItemCopyMatching(lookup as CFDictionary, &result)
                == errSecSuccess,
            let data = result as? Data
        else { return nil }
        return try? JSONDecoder().decode(CachedToken.self, from: data)
    }

    private func saveToken(_ token: CachedToken, query: [String: Any]) {
        guard let data = try? JSONEncoder().encode(token) else { return }
        let attributes = [kSecValueData as String: data]
        let status = SecItemUpdate(
            query as CFDictionary,
            attributes as CFDictionary
        )
        guard status == errSecItemNotFound else { return }

        var item = query.merging(attributes) { _, data in data }
        item[kSecAttrAccessible as String] =
            kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(item as CFDictionary, nil)
    }

    func approvalKey() async throws -> String {
        let keys = try credentials()
        let response: Approval = try await post(
            "/oauth2/Approval",
            ["appkey": keys.key, "secretkey": keys.secret]
        )
        return response.approval_key
    }

    private func post<T: Decodable & Sendable>(
        _ path: String,
        _ parameters: [String: String]
    ) async throws -> T {
        var body = parameters
        body["grant_type"] = "client_credentials"
        let response = await AF.request(
            baseURL + path,
            method: .post,
            parameters: body,
            encoding: JSONEncoding.default
        )
        .serializingDecodable(T.self, automaticallyCancelling: true).response
        try Task.checkCancellation()
        if let status = response.response?.statusCode,
            !(200..<300).contains(status)
        {
            let code = response.data.flatMap {
                try? JSONDecoder().decode(AuthenticationError.self, from: $0)
                    .error_code
            }
            throw KISError.authentication(status: status, code: code)
        }
        return try response.result.get()
    }

    func authenticatedHeaders(transactionID: String) async throws -> HTTPHeaders {
        let token = try await accessToken()
        return try headers(token: token, transactionID: transactionID)
    }

    private func headers(token: String, transactionID: String) throws -> HTTPHeaders {
        let keys = try credentials()
        return [
            "authorization": "Bearer " + token,
            "appkey": keys.key,
            "appsecret": keys.secret,
            "tr_id": transactionID,
            "custtype": "P",
        ]
    }

    func marketCapRanking(token: String) async throws -> [MarketCapEntry] {
        let headers = try headers(token: token, transactionID: "HHDFS76350100")
        let response = try await AF.request(
            baseURL + "/uapi/overseas-stock/v1/ranking/market-cap",
            parameters: [
                "AUTH": "", "EXCD": "NAS", "VOL_RANG": "0", "KEYB": "",
                "CURR_GB": "1",
            ],
            headers: headers
        )
        .validate().serializingDecodable(
            MarketCapResponse.self,
            automaticallyCancelling: true
        ).value
        guard response.rt_cd == "0" else {
            throw KISError.rejected(response.msg1)
        }
        return response.output2 ?? []
    }
}

private struct Token: Decodable {
    let access_token: String
    let access_token_token_expired: String?
    let expires_in: Double

    func cached(now: Date = Date()) -> CachedToken {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.timeZone = TimeZone(secondsFromGMT: 9 * 3600)
        format.dateFormat = "yyyy-MM-dd HH:mm:ss"
        let expires =
            access_token_token_expired.flatMap { format.date(from: $0) }
            ?? now.addingTimeInterval(expires_in)
        return CachedToken(
            value: access_token,
            expires: expires.addingTimeInterval(-60)
        )
    }
}

private struct CachedToken: Codable {
    let value: String
    let expires: Date
}

private struct Approval: Decodable { let approval_key: String }

struct MarketCapEntry: Decodable {
    let symb: String
    let ename: String?
    let name: String?
    let last: String?
    let rate: String?
}

private struct MarketCapResponse: Decodable {
    let rt_cd: String
    let msg1: String
    let output2: [MarketCapEntry]?
}

private struct AuthenticationError: Decodable {
    let error_code: String
}
