// Architecture: FunctionalCoreShell
// Layer: Domain / PureBusiness
import Foundation

enum FunctionalTYVCore {
    static func planTYVValue(_ commandTYVValue: RecordsTYVChange, fromTYVSource viewTYVState: RecordsTYVSnapshot) throws -> SaveTYVEffect {
        let candidateTYVValue = try EditTYVRules.applyTYVChange(commandTYVValue, toTYV: viewTYVState)
        return .commitTYVChange(candidateTYVValue: candidateTYVValue, expectedTYVRevision: viewTYVState.recordTYVRevision)
    }
}
