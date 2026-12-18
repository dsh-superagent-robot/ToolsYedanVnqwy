// Architecture: FunctionalCoreShell
// Layer: Data
import Foundation

struct DiskTYVEnvelope: Codable, Sendable {
    let schemaTYVVersion: Int
    let currentTYVSnapshot: RecordsTYVSnapshot

    private enum CodingKeys: String, CodingKey {
        case schemaTYVVersion = "schemaVersion"
        case currentTYVSnapshot = "snapshot"
    }
}

extension JSONEncoder {
    static var tyvEncoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

extension JSONDecoder {
    static var tyvDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
