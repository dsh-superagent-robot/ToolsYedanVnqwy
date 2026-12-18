// Architecture: FunctionalCoreShell
// Layer: Data
import Foundation

actor FileTYVStorage: RecordsTYVRepository {
    private let fileTYVURL: URL
    private var cachedTYVValue: RecordsTYVSnapshot?

    init(fileTYVURL: URL) {
        self.fileTYVURL = fileTYVURL
    }

    func loadTYVSnapshot() throws -> RecordsTYVSnapshot {
        if let cachedTYVValue { return cachedTYVValue }
        guard FileManager.default.fileExists(atPath: fileTYVURL.path) else {
            let emptyTYVValue = RecordsTYVSnapshot(recordTYVRevision: 0, storedTYVRecords: [], storedTYVTags: [])
            cachedTYVValue = emptyTYVValue
            return emptyTYVValue
        }
        let dataTYVValue = try Data(contentsOf: fileTYVURL)
        let envelopeTYVValue = try JSONDecoder.tyvDecoder.decode(DiskTYVEnvelope.self, from: dataTYVValue)
        guard envelopeTYVValue.schemaTYVVersion == 1 else { throw AppTYVError.corruptTYVData }
        try EditTYVRules.validateTYVSnapshot(envelopeTYVValue.currentTYVSnapshot)
        cachedTYVValue = envelopeTYVValue.currentTYVSnapshot
        return envelopeTYVValue.currentTYVSnapshot
    }

    func commitTYVChange(_ candidateTYVValue: RecordsTYVSnapshot, expectedTYVRevision recordTYVRevision: Int) throws -> RecordsTYVSnapshot {
        let savedTYVValue = try loadTYVSnapshot()
        guard savedTYVValue.recordTYVRevision == recordTYVRevision,
              candidateTYVValue.recordTYVRevision == recordTYVRevision,
              recordTYVRevision < Int.max else { throw AppTYVError.conflictTYVValue }
        try EditTYVRules.validateTYVSnapshot(candidateTYVValue)
        var nextTYVValue = candidateTYVValue
        nextTYVValue.recordTYVRevision += 1
        let payloadTYVValue = try JSONEncoder.tyvEncoder.encode(DiskTYVEnvelope(schemaTYVVersion: 1, currentTYVSnapshot: nextTYVValue))
        try FileManager.default.createDirectory(at: fileTYVURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try payloadTYVValue.write(to: fileTYVURL, options: .atomic)
        cachedTYVValue = nextTYVValue
        return nextTYVValue
    }
}
