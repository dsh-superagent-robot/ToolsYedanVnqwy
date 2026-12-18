// Architecture: FunctionalCoreShell
// Layer: Domain
import Foundation

enum RecordsTYVChange: Equatable, Sendable {
    case saveTYVRecord(RecordTYVDocument)
    case deleteTYVRecords([UUID])
    case moveTYVRecords([UUID], parentTYVID: UUID?)
    case addTYVTag(RecordTYVTag)
    case deleteTYVTag(UUID)
    case setTYVPageOrder(documentTYVID: UUID, pageOrderTYV: [UUID])
    case replaceTYVPages(documentTYVID: UUID, pagesTYV: [RecordTYVPage])

    private enum CodingKeys: String, CodingKey {
        case kind, record, ids, parentID, tag, documentID, pageOrder, pages
    }

    private enum Kind: String, Codable {
        case save, delete, move, addTag, deleteTag, setPageOrder, replacePages
    }
}

extension RecordsTYVChange: Codable {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decode(Kind.self, forKey: .kind)
        switch kind {
        case .save:
            self = .saveTYVRecord(try container.decode(RecordTYVDocument.self, forKey: .record))
        case .delete:
            self = .deleteTYVRecords(try container.decode([UUID].self, forKey: .ids))
        case .move:
            self = .moveTYVRecords(
                try container.decode([UUID].self, forKey: .ids),
                parentTYVID: try container.decodeIfPresent(UUID.self, forKey: .parentID)
            )
        case .addTag:
            self = .addTYVTag(try container.decode(RecordTYVTag.self, forKey: .tag))
        case .deleteTag:
            self = .deleteTYVTag(try container.decode(UUID.self, forKey: .ids))
        case .setPageOrder:
            self = .setTYVPageOrder(
                documentTYVID: try container.decode(UUID.self, forKey: .documentID),
                pageOrderTYV: try container.decode([UUID].self, forKey: .pageOrder)
            )
        case .replacePages:
            self = .replaceTYVPages(
                documentTYVID: try container.decode(UUID.self, forKey: .documentID),
                pagesTYV: try container.decode([RecordTYVPage].self, forKey: .pages)
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .saveTYVRecord(let record):
            try container.encode(Kind.save, forKey: .kind)
            try container.encode(record, forKey: .record)
        case .deleteTYVRecords(let ids):
            try container.encode(Kind.delete, forKey: .kind)
            try container.encode(ids, forKey: .ids)
        case .moveTYVRecords(let ids, let parentID):
            try container.encode(Kind.move, forKey: .kind)
            try container.encode(ids, forKey: .ids)
            try container.encodeIfPresent(parentID, forKey: .parentID)
        case .addTYVTag(let tag):
            try container.encode(Kind.addTag, forKey: .kind)
            try container.encode(tag, forKey: .tag)
        case .deleteTYVTag(let id):
            try container.encode(Kind.deleteTag, forKey: .kind)
            try container.encode(id, forKey: .ids)
        case .setTYVPageOrder(let documentID, let pageOrder):
            try container.encode(Kind.setPageOrder, forKey: .kind)
            try container.encode(documentID, forKey: .documentID)
            try container.encode(pageOrder, forKey: .pageOrder)
        case .replaceTYVPages(let documentID, let pages):
            try container.encode(Kind.replacePages, forKey: .kind)
            try container.encode(documentID, forKey: .documentID)
            try container.encode(pages, forKey: .pages)
        }
    }
}
