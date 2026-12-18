// Architecture: FunctionalCoreShell
// Layer: Application
import Foundation

struct RecordsTYVFeature: FeatureTYVAPI {
    let dataTYVRepository: any RecordsTYVRepository

    func loadTYVSnapshot() async throws -> RecordsTYVSnapshot {
        try await dataTYVRepository.loadTYVSnapshot()
    }

    func applyTYVEdit(_ commandTYVValue: RecordsTYVChange) async throws -> RecordsTYVSnapshot {
        let currentTYVValue = try await dataTYVRepository.loadTYVSnapshot()
        switch try FunctionalTYVCore.planTYVValue(commandTYVValue, fromTYVSource: currentTYVValue) {
        case .commitTYVChange(let candidateTYVValue, let recordTYVRevision):
            return try await dataTYVRepository.commitTYVChange(candidateTYVValue, expectedTYVRevision: recordTYVRevision)
        }
    }

    func searchTYV(queryTYV: String, sortTYV: RecordTYVSortOption) async throws -> [RecordTYVDocument] {
        let snapshotTYV = try await dataTYVRepository.loadTYVSnapshot()
        return snapshotTYV.searchTYV(queryTYV: queryTYV, sortTYV: sortTYV)
    }
}
