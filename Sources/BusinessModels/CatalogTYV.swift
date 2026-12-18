// Architecture: FunctionalCoreShell
// Layer: Domain
import Foundation

struct FilterTYVItem: Identifiable, Hashable, Sendable {
    let id: String
    let nameTYV: String
    let isPremiumTYV: Bool
}

struct FontTYVItem: Identifiable, Hashable, Sendable {
    let filenameTYV: String
    let nameTYV: String
    let isPremiumTYV: Bool
    var id: String { filenameTYV }
}

struct LanguageTYVItem: Identifiable, Hashable, Sendable {
    let langTYV: String
    let nameTYV: String
    var id: String { langTYV }
}

struct PaperTYVSize: Identifiable, Hashable, Sendable, Codable {
    var id: Int
    var nameTYV: String
    var pixWidthTYV: Double
    var pixHeightTYV: Double
    var mmWidthTYV: Double
    var mmHeightTYV: Double
    var inWidthTYV: Double
    var inHeightTYV: Double

    var pixelSizeTYV: CGSize { CGSize(width: pixWidthTYV, height: pixHeightTYV) }
}

/// 应用自带数据目录（滤镜、字体、颜色、语言、纸张）。
enum CatalogTYV {
    static let filtersTYV: [FilterTYVItem] = [
        .init(id: "original", nameTYV: "原图", isPremiumTYV: false),
        .init(id: "light", nameTYV: "增亮", isPremiumTYV: false),
        .init(id: "color", nameTYV: "彩色", isPremiumTYV: false),
        .init(id: "gray", nameTYV: "灰度", isPremiumTYV: false),
        .init(id: "bw", nameTYV: "黑白", isPremiumTYV: false),
        .init(id: "enhance", nameTYV: "增强", isPremiumTYV: true),
        .init(id: "hd", nameTYV: "高清", isPremiumTYV: true)
    ]

    static func filterTYV(idTYV: String) -> FilterTYVItem {
        filtersTYV.first { $0.id == idTYV } ?? filtersTYV[0]
    }

    static let fontsTYV: [FontTYVItem] = {
        guard let url = Bundle.main.url(forResource: "fonts", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let raw = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [[String: Any]] else {
            return fallbackFontsTYV
        }
        let items = raw.compactMap { entry -> FontTYVItem? in
            guard let filename = entry["filename"] as? String, let name = entry["name"] as? String else { return nil }
            return FontTYVItem(filenameTYV: filename, nameTYV: name, isPremiumTYV: entry["premium"] as? Bool ?? false)
        }
        return items.isEmpty ? fallbackFontsTYV : items
    }()

    private static let fallbackFontsTYV: [FontTYVItem] = [
        .init(filenameTYV: "PingFangSC-Regular", nameTYV: "苹方", isPremiumTYV: false),
        .init(filenameTYV: "Georgia", nameTYV: "Georgia", isPremiumTYV: false)
    ]

    static let colorWheelTYV = "color_wheel"

    static let colorsTYV: [String] = {
        guard let url = Bundle.main.url(forResource: "colors", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let raw = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String] else {
            return ["color_wheel", "#000000", "#FFFFFF", "#FF0006", "#0077ED", "#FABC12", "#78C729"]
        }
        return raw
    }()

    static let languagesTYV: [LanguageTYVItem] = {
        guard let url = Bundle.main.url(forResource: "languages", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let raw = try? JSONDecoder().decode(LanguagesTYV.self, from: data) else {
            return [.init(langTYV: "zh-Hans", nameTYV: "简体中文"), .init(langTYV: "en-US", nameTYV: "英语")]
        }
        return raw.languages.map { LanguageTYVItem(langTYV: $0.lang, nameTYV: $0.name) }
    }()

    static let paperSizesTYV: [PaperTYVSize] = [
        .init(id: 1, nameTYV: "Letter", pixWidthTYV: 612, pixHeightTYV: 792, mmWidthTYV: 215.9, mmHeightTYV: 279.4, inWidthTYV: 8.5, inHeightTYV: 11.0),
        .init(id: 2, nameTYV: "Legal", pixWidthTYV: 612, pixHeightTYV: 1008, mmWidthTYV: 215.9, mmHeightTYV: 355.6, inWidthTYV: 8.5, inHeightTYV: 14),
        .init(id: 3, nameTYV: "A3", pixWidthTYV: 842, pixHeightTYV: 1190, mmWidthTYV: 297.01, mmHeightTYV: 419.8, inWidthTYV: 11.69, inHeightTYV: 16.53),
        .init(id: 4, nameTYV: "A4", pixWidthTYV: 595, pixHeightTYV: 842, mmWidthTYV: 209.9, mmHeightTYV: 297.04, inWidthTYV: 8.26, inHeightTYV: 11.69),
        .init(id: 5, nameTYV: "A5", pixWidthTYV: 420, pixHeightTYV: 595, mmWidthTYV: 148.17, mmHeightTYV: 209.9, inWidthTYV: 5.83, inHeightTYV: 8.26),
        .init(id: 6, nameTYV: "B4", pixWidthTYV: 709, pixHeightTYV: 1001, mmWidthTYV: 250.12, mmHeightTYV: 353.13, inWidthTYV: 9.85, inHeightTYV: 13.9),
        .init(id: 7, nameTYV: "B5", pixWidthTYV: 499, pixHeightTYV: 709, mmWidthTYV: 176.04, mmHeightTYV: 250.12, inWidthTYV: 6.93, inHeightTYV: 9.85),
        .init(id: 8, nameTYV: "Executive", pixWidthTYV: 522, pixHeightTYV: 756, mmWidthTYV: 184.15, mmHeightTYV: 266.7, inWidthTYV: 7.25, inHeightTYV: 10.5),
        .init(id: 9, nameTYV: "COMM10", pixWidthTYV: 297, pixHeightTYV: 684, mmWidthTYV: 104.8, mmHeightTYV: 241.3, inWidthTYV: 4.12, inHeightTYV: 9.5),
        .init(id: 10, nameTYV: "US5*7", pixWidthTYV: 360, pixHeightTYV: 504, mmWidthTYV: 127, mmHeightTYV: 177.8, inWidthTYV: 5.0, inHeightTYV: 7.0),
        .init(id: 11, nameTYV: "US4*8", pixWidthTYV: 288, pixHeightTYV: 576, mmWidthTYV: 101.6, mmHeightTYV: 203.2, inWidthTYV: 4.0, inHeightTYV: 8.0),
        .init(id: 12, nameTYV: "US4*6", pixWidthTYV: 288, pixHeightTYV: 432, mmWidthTYV: 101.6, mmHeightTYV: 152.4, inWidthTYV: 4.0, inHeightTYV: 6.0)
    ]

    static func paperTYV(namedTYV name: String) -> PaperTYVSize? {
        paperSizesTYV.first { $0.nameTYV == name }
    }

    static func regionNameTYV(forTYV code: String) -> String {
        Locale(identifier: "zh-Hans").localizedString(forRegionCode: code) ?? code
    }

    static var regionCodesTYV: [String] {
        Locale.Region.isoRegions.map(\.identifier).filter { $0.count == 2 }.sorted()
    }
}

private struct LanguagesTYV: Codable {
    struct EntryTYV: Codable {
        let lang: String
        let name: String
    }
    let languages: [EntryTYV]
}
