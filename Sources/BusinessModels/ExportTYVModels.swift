// Architecture: FunctionalCoreShell
// Layer: Application
import Foundation

enum TYVExportFormat: String, Codable, Sendable {
    case pdf
    case image
}

struct PDFTYVOptions: Sendable {
    var paperNameTYV: String = "A4"
    var pagePositionTYV: Int = 4
    var startPageTYV: Int = 1
    var marginsTYV: MarginsTYV = .default
    var includePageNumbersTYV: Bool = true
    var watermarkTextTYV: String = ""
    var imageScaleTYV: Double = 1.0
    var pdfQualityTYV: Double = 0.9
    var passwordTYV: String?
    var pageModeTYV: Int = 1
}

struct MarginsTYV: Codable, Equatable, Hashable, Sendable {
    var topTYV: Int
    var rightTYV: Int
    var bottomTYV: Int
    var leftTYV: Int

    static let `default` = MarginsTYV(topTYV: 3, rightTYV: 3, bottomTYV: 3, leftTYV: 3)

    var summaryTYV: String { "\(topTYV) / \(rightTYV) / \(bottomTYV) / \(leftTYV) mm" }
}

enum PagePositionTYV: Int, CaseIterable, Sendable {
    case topLeft = 0, topCenter = 1, topRight = 2, bottomLeft = 3, bottomCenter = 4, bottomRight = 5

    var titleTYV: String {
        switch self {
        case .topLeft: "左上"
        case .topCenter: "中上"
        case .topRight: "右上"
        case .bottomLeft: "左下"
        case .bottomCenter: "中下"
        case .bottomRight: "右下"
        }
    }

    static let xRatiosTYV: [Double] = [0.03, 0.5, 0.97, 0.03, 0.5, 0.97]
    static let yRatiosTYV: [Double] = [0.02, 0.02, 0.02, 0.98, 0.98, 0.98]
}

enum PageModeTYV: Int, CaseIterable, Sendable {
    case facingPages = 0
    case singlePage = 1

    var titleTYV: String {
        switch self {
        case .facingPages: "对页"
        case .singlePage: "单页"
        }
    }
}

/// 页面选择的 4 类额度与 8 个限额展示位。
enum QuotaTYVKind: String, CaseIterable, Sendable {
    case scan
    case export
    case watermark
    case imageToText
    case zip
    case signature

    var titleTYV: String {
        switch self {
        case .scan: "扫描"
        case .export: "导出"
        case .watermark: "水印"
        case .imageToText: "图转文字"
        case .zip: "ZIP"
        case .signature: "电子签名"
        }
    }
}
