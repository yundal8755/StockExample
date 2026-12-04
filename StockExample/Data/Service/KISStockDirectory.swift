import Alamofire
import Foundation
import ZIPFoundation

nonisolated enum KISStockDirectory {
    /* 홈 더미 모드에서 실시간 데이터 연결을 일시 중지합니다.
    static func nasdaq100() async throws -> Set<String> {
        let url =
            "https://new.real.download.dws.co.kr/common/master/frgn_code.mst.zip"
        let data = try await AF.request(url).validate()
            .serializingData(automaticallyCancelling: true).value
        let archive = try Archive(data: data, accessMode: .read)
        guard let entry = archive["frgn_code.mst"],
            entry.uncompressedSize <= 2_000_000
        else {
            throw KISError.rejected("종목 마스터 파일을 읽을 수 없습니다.")
        }
        var master = Data()
        _ = try archive.extract(entry) { master.append($0) }
        let members = members(in: master)
        guard !members.isEmpty else {
            throw KISError.rejected("나스닥 100 편입 종목을 찾지 못했습니다.")
        }
        return members
    }
    */

    static func members(in master: Data) -> Set<String> {
        // The master is CP949. Read the ASCII symbol and fixed-width flags by byte.
        Set(
            master.split(separator: 0x0A).compactMap { rawLine in
                let line = rawLine.last == 0x0D ? rawLine.dropLast() : rawLine
                guard line.count >= 25, line.first == 0x51 else { return nil }
                let flags = line.suffix(14)
                guard flags[flags.startIndex + 5] == 0x31,
                    flags.dropFirst(7).prefix(4).elementsEqual("NASD".utf8)
                else { return nil }
                let ticker = String(
                    decoding: line.dropFirst().prefix(10),
                    as: UTF8.self
                )
                .trimmingCharacters(in: .whitespaces)
                return ticker.isEmpty ? nil : ticker
            }
        )
    }
}
