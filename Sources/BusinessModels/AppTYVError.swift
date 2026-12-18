// Architecture: FunctionalCoreShell
// Layer: Domain
import Foundation

enum AppTYVError: Error, LocalizedError, Equatable {
    case emptyTYVTitle
    case duplicateTYVIdentifier
    case notTYVFound
    case conflictTYVValue
    case corruptTYVData
    case operationTYVBusy
    case cannotNestTYVFolder
    case invalidTYVTarget
    case imageTYVUnavailable
    case exportTYVFailed

    var errorDescription: String? {
        switch self {
        case .emptyTYVTitle: "请填写名称"
        case .duplicateTYVIdentifier: "数据标识重复"
        case .notTYVFound: "记录已不存在"
        case .conflictTYVValue: "数据已更新，请刷新后重试"
        case .corruptTYVData: "无法读取保存的数据"
        case .operationTYVBusy: "操作进行中，请稍后重试"
        case .cannotNestTYVFolder: "You cannot nest folder in another folder"
        case .invalidTYVTarget: "目标位置不可用"
        case .imageTYVUnavailable: "图像不可用，请重新拍摄"
        case .exportTYVFailed: "导出失败，请稍后重试"
        }
    }
}
