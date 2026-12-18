// Architecture: FunctionalCoreShell
// Layer: Application
import Foundation

enum RecordsTYVAssembly {
    static func makeTYVFeature(fileTYVURL: URL) throws -> any FeatureTYVAPI {
        makeTYVFeature(dataTYVRepository: FileTYVStorage(fileTYVURL: fileTYVURL))
    }

    static func makeTYVFeature(dataTYVRepository: any RecordsTYVRepository) -> any FeatureTYVAPI {
        RecordsTYVFeature(dataTYVRepository: dataTYVRepository)
    }
}
