import Foundation
import Network
import OSLog

nonisolated struct KISQuoteSocket {
    /* 홈 더미 모드에서 실시간 데이터 연결을 일시 중지합니다.
    private let url: URL

    init(url: URL = URL(string: "ws://ops.koreainvestment.com:21000/tryitout")!)
    {
        self.url = url
    }

    private let logger = Logger(
        subsystem: "StockExample",
        category: "KISWebSocket"
    )
    func receive(stocks: [Stock], key: String, emit: (QuoteUpdate) -> Void)
        async throws
    {
        var sessionRetryDelays = [5, 15, 40][...]
        var canRetryTransport = true
        while true {
            do {
                try await connect(stocks: stocks, key: key, emit: emit)
                return
            } catch KISError.realtimeSessionOccupied {
                guard let delay = sessionRetryDelays.popFirst() else {
                    throw KISError.realtimeSessionOccupied
                }
                logger.notice(
                    "KIS session occupied (OPSP8996). Retrying with the existing approval key in \(delay)s"
                )
                try await Task.sleep(for: .seconds(delay))
            } catch let failure as TransportFailure {
                guard failure.isRetryable, canRetryTransport else {
                    throw failure
                }
                canRetryTransport = false
                logger.notice(
                    "Retrying WebSocket with the existing approval key"
                )
                try await Task.sleep(for: .seconds(2))
            }
        }
    }

    private func connect(
        stocks: [Stock],
        key: String,
        emit: (QuoteUpdate) -> Void
    ) async throws {
        let options = NWProtocolWebSocket.Options()
        options.autoReplyPing = true
        let parameters = NWParameters.tcp
        parameters.defaultProtocolStack.applicationProtocols.insert(
            options,
            at: 0
        )
        let socket = NWConnection(to: .url(url), using: parameters)
        var pendingSymbol: String?
        var confirmed = 0
        var stage = "handshake"
        do {
            try await withTaskCancellationHandler {
                try Task.checkCancellation()
                defer { socket.cancel() }

                let subscriptionDeadline = Task {
                    try await Task.sleep(for: .seconds(25))
                    socket.cancel()
                }
                defer { subscriptionDeadline.cancel() }
                try await waitForHandshake(socket)
                logger.info("WebSocket handshake confirmed")

                var lastRejection: String?
                for stock in stocks {
                    pendingSymbol = stock.ticker
                    let symbol = "D" + stock.exchange + stock.ticker
                    let request =
                        [
                            "header": [
                                "approval_key": key, "custtype": "P",
                                "tr_type": "1", "content-type": "utf-8",
                            ],
                            "body": [
                                "input": [
                                    "tr_id": "HDFSCNT0", "tr_key": symbol,
                                ]
                            ],
                        ] as [String: Any]
                    let data = try JSONSerialization.data(
                        withJSONObject: request
                    )
                    stage = "subscription send"
                    try await send(data, opcode: .text, to: socket)

                    stage = "subscription acknowledgement"
                    while let control = try await nextControl(
                        from: socket,
                        emit: emit
                    ) {
                        guard let body = control.body else { continue }
                        if body.msg_cd == "OPSP8996" {
                            throw KISError.realtimeSessionOccupied
                        }
                        if control.header.tr_id != "HDFSCNT0" {
                            if body.rt_cd != "0" {
                                throw KISError.rejected(body.rejection)
                            }
                            continue
                        }
                        if let returnedSymbol = control.header.tr_key,
                            !returnedSymbol.isEmpty, returnedSymbol != symbol
                        {
                            continue
                        }
                        if body.rt_cd == "0"
                            || body.msg1 == "ALREADY IN SUBSCRIBE"
                        {
                            confirmed += 1
                            logger.info(
                                "Subscription confirmed for \(stock.ticker, privacy: .public)"
                            )
                        } else if control.header.tr_key == symbol {
                            logger.notice(
                                "Subscription rejected for \(stock.ticker, privacy: .public)"
                            )
                            lastRejection = "\(stock.ticker): \(body.rejection)"
                        } else {
                            throw KISError.rejected(body.rejection)
                        }
                        break
                    }
                    try await Task.sleep(for: .milliseconds(150))
                }

                subscriptionDeadline.cancel()
                guard confirmed > 0 else {
                    throw KISError.rejected(
                        lastRejection ?? "KIS 실시간 구독을 등록하지 못했습니다."
                    )
                }
                pendingSymbol = nil
                stage = "trade stream"
                while !Task.isCancelled {
                    if let body = try await nextControl(
                        from: socket,
                        emit: emit
                    )?.body, body.rt_cd != "0" {
                        if body.msg_cd == "OPSP8996" {
                            throw KISError.realtimeSessionOccupied
                        }
                        throw KISError.rejected(body.rejection)
                    }
                }
            } onCancel: {
                socket.cancel()
            }
        } catch {
            try Task.checkCancellation()
            let symbol = pendingSymbol ?? "-"
            if let kisError = error as? KISError {
                logger.error(
                    "KIS protocol error during \(stage, privacy: .public), symbol: \(symbol, privacy: .public): \(kisError.localizedDescription, privacy: .public)"
                )
                throw kisError
            }
            if let decodingError = error as? DecodingError {
                let context: DecodingError.Context
                switch decodingError {
                case .keyNotFound(_, let value), .typeMismatch(_, let value),
                    .valueNotFound(_, let value), .dataCorrupted(let value):
                    context = value
                @unknown default:
                    throw KISError.invalidFrame
                }
                logger.error(
                    "KIS control decoding failed during \(stage, privacy: .public), symbol: \(symbol, privacy: .public), field depth: \(context.codingPath.count)"
                )
                throw KISError.invalidFrame
            }

            let failure: NSError
            if let networkError = error as? NWError,
                case .posix(let code) = networkError
            {
                failure = NSError(
                    domain: NSPOSIXErrorDomain,
                    code: Int(code.rawValue)
                )
            } else if let socketEnd = error as? ReceiveEnd {
                failure = NSError(domain: "KISWebSocket", code: socketEnd.code)
            } else {
                failure = error as NSError
            }
            logger.error(
                "Socket failed during \(stage, privacy: .public), symbol: \(symbol, privacy: .public), confirmed: \(confirmed), error: \(failure.domain, privacy: .public) \(failure.code)"
            )
            throw TransportFailure(
                ticker: pendingSymbol,
                confirmed: confirmed,
                domain: failure.domain,
                code: failure.code
            )
        }
    }

    private func waitForHandshake(_ socket: NWConnection) async throws {
        try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<Void, Error>) in
            socket.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    socket.stateUpdateHandler = nil
                    continuation.resume()
                case .failed(let error):
                    socket.stateUpdateHandler = nil
                    continuation.resume(throwing: error)
                case .cancelled:
                    socket.stateUpdateHandler = nil
                    continuation.resume(throwing: URLError(.timedOut))
                default:
                    break
                }
            }
            socket.start(
                queue: DispatchQueue(label: "StockExample.KISWebSocket")
            )
        }
    }

    private func send(
        _ data: Data,
        opcode: NWProtocolWebSocket.Opcode,
        to socket: NWConnection
    ) async throws {
        let metadata = NWProtocolWebSocket.Metadata(opcode: opcode)
        let context = NWConnection.ContentContext(
            identifier: "KISWebSocket",
            metadata: [metadata]
        )
        try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<Void, Error>) in
            socket.send(
                content: data,
                contentContext: context,
                isComplete: true,
                completion: .contentProcessed { error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume()
                    }
                }
            )
        }
    }

    private func nextControl(
        from socket: NWConnection,
        emit: (QuoteUpdate) -> Void
    ) async throws -> Control? {
        while !Task.isCancelled {
            let frame: Data? = try await withCheckedThrowingContinuation {
                continuation in
                socket.receiveMessage { data, context, _, error in
                    let metadata =
                        context?.protocolMetadata(
                            definition: NWProtocolWebSocket.definition
                        )
                        as? NWProtocolWebSocket.Metadata
                    if let metadata, metadata.opcode == .close {
                        continuation.resume(
                            throwing: ReceiveEnd(closeCode: metadata.closeCode)
                        )
                    } else if let error {
                        continuation.resume(throwing: error)
                    } else if metadata?.opcode == .pong
                        || metadata?.opcode == .ping
                    {
                        continuation.resume(returning: nil)
                    } else if let data, !data.isEmpty {
                        continuation.resume(returning: data)
                    } else {
                        // A transport EOF carries no WebSocket Close code.
                        continuation.resume(throwing: ReceiveEnd(code: 1006))
                    }
                }
            }
            guard let data = frame else { continue }
            let text = String(decoding: data, as: UTF8.self)
            if text.first == "{" {
                let control = try JSONDecoder().decode(Control.self, from: data)
                if control.header.tr_id == "PINGPONG" {
                    try await send(data, opcode: .pong, to: socket)
                } else {
                    return control
                }
            } else {
                for update in try Self.trades(text) { emit(update) }
            }
        }
        return nil
    }

    private struct ReceiveEnd: Error {
        let code: Int

        init(code: Int) {
            self.code = code
        }

        init(closeCode: NWProtocolWebSocket.CloseCode) {
            switch closeCode {
            case .protocolCode(let value): code = Int(value.rawValue)
            case .applicationCode(let value), .privateCode(let value):
                code = Int(value)
            @unknown default: code = 1006
            }
        }
    }

    struct TransportFailure: LocalizedError {
        let ticker: String?
        let confirmed: Int
        let domain: String
        let code: Int

        var isRetryable: Bool {
            if domain == NSPOSIXErrorDomain { return code == 54 || code == 57 }
            if domain == "KISWebSocket" {
                return [1001, 1006, 1011, 1012, 1013].contains(code)
            }
            return domain == NSURLErrorDomain
                && [
                    URLError.networkConnectionLost.rawValue,
                    URLError.timedOut.rawValue,
                ].contains(code)
        }

        var errorDescription: String? {
            if let ticker {
                return
                    "KIS 실시간 연결이 \(ticker) 구독 중 끊겼습니다. (등록 \(confirmed)건, 오류 \(code))"
            }
            return "KIS 실시간 연결이 끊겼습니다. (등록 \(confirmed)건, 오류 \(code))"
        }
    }
    */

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
                // KIS can echo the approval key in msg1.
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
