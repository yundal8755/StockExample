import Alamofire
import Foundation
import ZIPFoundation

enum KISStockDirectory {

    static func members(in master: Data) -> Set<String> {
        Set(
            master.split(separator: 0x0A).compactMap { rawLine in

                let line = rawLine.last == 0x0D ? rawLine.dropLast() : rawLine

                guard line.count >= 25, line.first == 0x51 else { return nil }

                let flags = line.suffix(14)

                guard flags[flags.startIndex + 5] == 0x31,
                    flags.dropFirst(7).prefix(4).elementsEqual("NASD".utf8) else { return nil }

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
