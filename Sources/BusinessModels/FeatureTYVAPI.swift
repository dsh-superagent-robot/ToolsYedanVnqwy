// Architecture: FunctionalCoreShell
// Layer: Domain
import Foundation

protocol FeatureTYVAPI: Sendable {
    func loadTYVSnapshot() async throws -> RecordsTYVSnapshot
    func applyTYVEdit(_ commandTYVValue: RecordsTYVChange) async throws -> RecordsTYVSnapshot
    func searchTYV(queryTYV: String, sortTYV: RecordTYVSortOption) async throws -> [RecordTYVDocument]
}
