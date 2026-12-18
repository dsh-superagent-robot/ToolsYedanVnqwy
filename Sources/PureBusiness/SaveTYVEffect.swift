// Architecture: FunctionalCoreShell
// Layer: Domain
import Foundation

enum SaveTYVEffect {
    case commitTYVChange(candidateTYVValue: RecordsTYVSnapshot, expectedTYVRevision: Int)
}
