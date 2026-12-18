// Architecture: FunctionalCoreShell
// Layer: Domain
import Foundation

protocol RecordsTYVRepository: Sendable {
    func loadTYVSnapshot() async throws -> RecordsTYVSnapshot
    func commitTYVChange(_ candidateTYVValue: RecordsTYVSnapshot, expectedTYVRevision recordTYVRevision: Int) async throws -> RecordsTYVSnapshot
}
