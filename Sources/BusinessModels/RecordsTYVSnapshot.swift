// Architecture: FunctionalCoreShell
// Layer: Domain
import Foundation

struct RecordsTYVSnapshot: Codable, Equatable, Sendable {
    var recordTYVRevision: Int
    var storedTYVRecords: [RecordTYVDocument]
    var storedTYVTags: [RecordTYVTag]

    private enum CodingKeys: String, CodingKey {
        case recordTYVRevision = "revision"
        case storedTYVRecords = "records"
        case storedTYVTags = "tags"
    }

    init(recordTYVRevision: Int = 0, storedTYVRecords: [RecordTYVDocument] = [], storedTYVTags: [RecordTYVTag] = []) {
        self.recordTYVRevision = recordTYVRevision
        self.storedTYVRecords = storedTYVRecords
        self.storedTYVTags = storedTYVTags
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        recordTYVRevision = try container.decode(Int.self, forKey: .recordTYVRevision)
        storedTYVRecords = try container.decode([RecordTYVDocument].self, forKey: .storedTYVRecords)
        storedTYVTags = try container.decodeIfPresent([RecordTYVTag].self, forKey: .storedTYVTags) ?? []
    }

    /// 根目录下的文档与文件夹（按父级 + 排序）。
    func childrenTYV(ofTYVParent parentTYVID: UUID?) -> [RecordTYVDocument] {
        storedTYVRecords.filter { $0.parentID == parentTYVID }
    }

    func documentTYV(idTYV: UUID) -> RecordTYVDocument? {
        storedTYVRecords.first { $0.id == idTYV }
    }

    /// 递归收集某个文件夹下的全部后代，用于移动时的环检测。
    func descendantIDsTYV(ofTYVFolder folderTYVID: UUID) -> Set<UUID> {
        var result: Set<UUID> = []
        var frontier: [UUID] = [folderTYVID]
        while let current = frontier.popLast() {
            for record in storedTYVRecords where record.parentID == current && !result.contains(record.id) {
                result.insert(record.id)
                if record.isFolder { frontier.append(record.id) }
            }
        }
        return result
    }

    func allTagsTYV() -> [String] {
        var seen = Set<String>()
        var ordered: [String] = []
        for tag in storedTYVTags.sorted(by: { $0.name < $1.name }) where seen.insert(tag.name).inserted {
            ordered.append(tag.name)
        }
        for document in storedTYVRecords where !document.isFolder {
            for tag in document.tags where seen.insert(tag).inserted {
                ordered.append(tag)
            }
        }
        return ordered
    }

    /// 按名称、标签、正文（全文内容）三类匹配，忽略大小写，返回归一化后的结果。
    func searchTYV(queryTYV: String, sortTYV: RecordTYVSortOption) -> [RecordTYVDocument] {
        let normalized = EditTYVRules.normalizeTYVSearchTerm(queryTYV)
        let filtered: [RecordTYVDocument]
        if normalized.isEmpty {
            filtered = storedTYVRecords
        } else {
            let terms = normalized.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" }).map(String.init)
            filtered = storedTYVRecords.filter { document in
                if document.name.lowercased().contains(normalized) { return true }
                if !document.isFolder && document.tags.contains(where: { $0.lowercased().contains(normalized) }) { return true }
                if !document.isFolder && document.content.lowercased().contains(normalized) { return true }
                if document.isFolder { return false }
                return terms.count > 1 && terms.allSatisfy { term in
                    document.name.lowercased().contains(term)
                        || document.content.lowercased().contains(term)
                        || document.tags.contains(where: { $0.lowercased().contains(term) })
                }
            }
        }
        return EditTYVRules.sortTYVDocuments(filtered, byTYV: sortTYV)
    }
}
