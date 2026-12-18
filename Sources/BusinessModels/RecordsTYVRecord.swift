// Architecture: FunctionalCoreShell
// Layer: Domain
import Foundation

/// 归一化坐标点（0…1），与图像像素解耦。
struct RecordTYVPoint: Codable, Hashable, Sendable {
    var x: Double
    var y: Double

    static let unitSquare: [RecordTYVPoint] = [
        .init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 0, y: 1)
    ]
    static let insetSquare: [RecordTYVPoint] = [
        .init(x: 0.05, y: 0.05), .init(x: 0.8, y: 0.05), .init(x: 0.8, y: 0.8), .init(x: 0.05, y: 0.8)
    ]
}

/// 归一化矩形，用于叠加内容在页面内的布局。
struct RecordTYVRect: Codable, Hashable, Sendable {
    var x: Double
    var y: Double
    var width: Double
    var height: Double

    static let centered = RecordTYVRect(x: 0.2, y: 0.4, width: 0.6, height: 0.2)
}

enum RecordTYVOverlayKind: String, Codable, CaseIterable, Sendable {
    case text
    case signature
    case imageSignature
    case date
    case check
    case watermark
    case drawing
}

struct RecordTYVOverlay: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var kind: RecordTYVOverlayKind
    var text: String
    var fontFamily: String
    var fontSize: Double
    var colorHex: String
    var opacity: Double
    var bold: Bool
    var italic: Bool
    var underline: Bool
    var alignment: Int
    var frame: RecordTYVRect
    var rotation: Double
    var imageFileName: String?
    var checkStyle: Int
    var dateStyle: Int
    var dateFormat: Int
    var includeTime: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        kind: RecordTYVOverlayKind,
        text: String = "",
        fontFamily: String = "PingFangSC-Regular",
        fontSize: Double = 24,
        colorHex: String = "#2C2C2E",
        opacity: Double = 1,
        bold: Bool = false,
        italic: Bool = false,
        underline: Bool = false,
        alignment: Int = 0,
        frame: RecordTYVRect = .centered,
        rotation: Double = 0,
        imageFileName: String? = nil,
        checkStyle: Int = 0,
        dateStyle: Int = 0,
        dateFormat: Int = 0,
        includeTime: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.kind = kind
        self.text = text
        self.fontFamily = fontFamily
        self.fontSize = fontSize
        self.colorHex = colorHex
        self.opacity = opacity
        self.bold = bold
        self.italic = italic
        self.underline = underline
        self.alignment = alignment
        self.frame = frame
        self.rotation = rotation
        self.imageFileName = imageFileName
        self.checkStyle = checkStyle
        self.dateStyle = dateStyle
        self.dateFormat = dateFormat
        self.includeTime = includeTime
        self.createdAt = createdAt
    }
}

struct RecordTYVEraseStroke: Codable, Hashable, Sendable {
    var points: [RecordTYVPoint]
    var width: Double
    /// true 表示擦除（白底），false 表示还原（恢复原图）。
    var erase: Bool
}

struct RecordTYVPage: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var imageFileName: String
    var originalFileName: String
    var cropPoints: [RecordTYVPoint]
    var rotation: Int
    var filterID: String
    var brightness: Double
    var contrast: Double
    var eraseStrokes: [RecordTYVEraseStroke]
    var overlays: [RecordTYVOverlay]
    var recognizedText: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        imageFileName: String,
        originalFileName: String,
        cropPoints: [RecordTYVPoint] = RecordTYVPoint.insetSquare,
        rotation: Int = 0,
        filterID: String = "original",
        brightness: Double = 0,
        contrast: Double = 0,
        eraseStrokes: [RecordTYVEraseStroke] = [],
        overlays: [RecordTYVOverlay] = [],
        recognizedText: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.imageFileName = imageFileName
        self.originalFileName = originalFileName
        self.cropPoints = cropPoints
        self.rotation = rotation
        self.filterID = filterID
        self.brightness = brightness
        self.contrast = contrast
        self.eraseStrokes = eraseStrokes
        self.overlays = overlays
        self.recognizedText = recognizedText
        self.createdAt = createdAt
    }
}

struct RecordTYVDocument: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var name: String
    var date: Date
    var tags: [String]
    var parentID: UUID?
    var isFolder: Bool
    var isCloudOnly: Bool
    var isLocked: Bool
    var isCompressed: Bool
    var isPasswordProtected: Bool
    var pdfPassword: String?
    var content: String
    var pages: [RecordTYVPage]
    var iCloudBackup: Bool
    var googleDriveBackup: Bool
    var oneDriveBackup: Bool
    var updatedAt: Date
    var pagingPositionTYV: Int
    var pagingModeTYV: Int
    var pagingMarginsTYV: MarginsTYV
    var startPageNumberTYV: Int
    var watermarkTextTYV: String

    init(
        id: UUID = UUID(),
        name: String,
        date: Date = Date(),
        tags: [String] = [],
        parentID: UUID? = nil,
        isFolder: Bool = false,
        isCloudOnly: Bool = false,
        isLocked: Bool = false,
        isCompressed: Bool = false,
        isPasswordProtected: Bool = false,
        pdfPassword: String? = nil,
        content: String = "",
        pages: [RecordTYVPage] = [],
        iCloudBackup: Bool = false,
        googleDriveBackup: Bool = false,
        oneDriveBackup: Bool = false,
        updatedAt: Date = Date(),
        pagingPositionTYV: Int = 4,
        pagingModeTYV: Int = 1,
        pagingMarginsTYV: MarginsTYV = .default,
        startPageNumberTYV: Int = 1,
        watermarkTextTYV: String = ""
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.tags = tags
        self.parentID = parentID
        self.isFolder = isFolder
        self.isCloudOnly = isCloudOnly
        self.isLocked = isLocked
        self.isCompressed = isCompressed
        self.isPasswordProtected = isPasswordProtected
        self.pdfPassword = pdfPassword
        self.content = content
        self.pages = pages
        self.iCloudBackup = iCloudBackup
        self.googleDriveBackup = googleDriveBackup
        self.oneDriveBackup = oneDriveBackup
        self.updatedAt = updatedAt
        self.pagingPositionTYV = pagingPositionTYV
        self.pagingModeTYV = pagingModeTYV
        self.pagingMarginsTYV = pagingMarginsTYV
        self.startPageNumberTYV = startPageNumberTYV
        self.watermarkTextTYV = watermarkTextTYV
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        date = try container.decode(Date.self, forKey: .date)
        tags = try container.decodeIfPresent([String].self, forKey: .tags) ?? []
        parentID = try container.decodeIfPresent(UUID.self, forKey: .parentID)
        isFolder = try container.decodeIfPresent(Bool.self, forKey: .isFolder) ?? false
        isCloudOnly = try container.decodeIfPresent(Bool.self, forKey: .isCloudOnly) ?? false
        isLocked = try container.decodeIfPresent(Bool.self, forKey: .isLocked) ?? false
        isCompressed = try container.decodeIfPresent(Bool.self, forKey: .isCompressed) ?? false
        isPasswordProtected = try container.decodeIfPresent(Bool.self, forKey: .isPasswordProtected) ?? false
        pdfPassword = try container.decodeIfPresent(String.self, forKey: .pdfPassword)
        content = try container.decodeIfPresent(String.self, forKey: .content) ?? ""
        pages = try container.decodeIfPresent([RecordTYVPage].self, forKey: .pages) ?? []
        iCloudBackup = try container.decodeIfPresent(Bool.self, forKey: .iCloudBackup) ?? false
        googleDriveBackup = try container.decodeIfPresent(Bool.self, forKey: .googleDriveBackup) ?? false
        oneDriveBackup = try container.decodeIfPresent(Bool.self, forKey: .oneDriveBackup) ?? false
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? date
        pagingPositionTYV = try container.decodeIfPresent(Int.self, forKey: .pagingPositionTYV) ?? 4
        pagingModeTYV = try container.decodeIfPresent(Int.self, forKey: .pagingModeTYV) ?? 1
        pagingMarginsTYV = try container.decodeIfPresent(MarginsTYV.self, forKey: .pagingMarginsTYV) ?? .default
        startPageNumberTYV = try container.decodeIfPresent(Int.self, forKey: .startPageNumberTYV) ?? 1
        watermarkTextTYV = try container.decodeIfPresent(String.self, forKey: .watermarkTextTYV) ?? ""
    }

    var pageCountTYV: Int { pages.count }
    var displayNameTYV: String { name }
}

/// 文档库排序选项：4 个界面选项对齐 4 条排序实现。
enum RecordTYVSortOption: Int, CaseIterable, Codable, Sendable {
    case nameAscending = 0
    case nameDescending = 1
    case dateDescending = 2
    case dateAscending = 3

    var titleTYV: String {
        switch self {
        case .nameAscending: "名称（A-Z）"
        case .nameDescending: "名称（Z-A）"
        case .dateDescending: "创建时间（降序）"
        case .dateAscending: "创建时间（升序）"
        }
    }

    var summaryTYV: String {
        switch self {
        case .nameAscending: "名称升序"
        case .nameDescending: "名称降序"
        case .dateDescending: "时间降序"
        case .dateAscending: "时间升序"
        }
    }
}

struct RecordTYVTag: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var name: String
    var createdAt: Date

    init(id: UUID = UUID(), name: String, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
    }
}
