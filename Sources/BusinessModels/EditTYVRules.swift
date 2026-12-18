// Architecture: FunctionalCoreShell
// Layer: Domain
import Foundation

enum EditTYVRules {
    static func normalizeTYVSearchTerm(_ termTYV: String) -> String {
        termTYV.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func validateTYVSnapshot(_ currentTYVSnapshot: RecordsTYVSnapshot) throws {
        guard currentTYVSnapshot.recordTYVRevision >= 0 else { throw AppTYVError.corruptTYVData }
        guard Set(currentTYVSnapshot.storedTYVRecords.map(\.id)).count == currentTYVSnapshot.storedTYVRecords.count else {
            throw AppTYVError.duplicateTYVIdentifier
        }
        guard Set(currentTYVSnapshot.storedTYVTags.map(\.id)).count == currentTYVSnapshot.storedTYVTags.count else {
            throw AppTYVError.duplicateTYVIdentifier
        }
        guard currentTYVSnapshot.storedTYVRecords.allSatisfy({ !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else {
            throw AppTYVError.emptyTYVTitle
        }
        let identifiers = Set(currentTYVSnapshot.storedTYVRecords.map(\.id))
        for record in currentTYVSnapshot.storedTYVRecords {
            if let parent = record.parentID, !identifiers.contains(parent) {
                throw AppTYVError.invalidTYVTarget
            }
        }
        for record in currentTYVSnapshot.storedTYVRecords where record.isFolder {
            if currentTYVSnapshot.descendantIDsTYV(ofTYVFolder: record.id).contains(record.id) {
                throw AppTYVError.cannotNestTYVFolder
            }
        }
    }

    static func applyTYVChange(_ changeTYV: RecordsTYVChange, toTYV inputTYV: RecordsTYVSnapshot) throws -> RecordsTYVSnapshot {
        try validateTYVSnapshot(inputTYV)
        var nextTYV = inputTYV
        switch changeTYV {
        case .saveTYVRecord(var recordTYV):
            recordTYV.name = recordTYV.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !recordTYV.name.isEmpty else { throw AppTYVError.emptyTYVTitle }
            guard recordTYV.pageCountTYV >= 0 else { throw AppTYVError.corruptTYVData }
            if let indexTYV = nextTYV.storedTYVRecords.firstIndex(where: { $0.id == recordTYV.id }) {
                nextTYV.storedTYVRecords[indexTYV] = recordTYV
            } else {
                nextTYV.storedTYVRecords.append(recordTYV)
            }
            let hasTagTYV = nextTYV.storedTYVTags.contains(where: { $0.name == "最近" })
            if !hasTagTYV { nextTYV.storedTYVTags.append(.init(name: "最近")) }

        case .deleteTYVRecords(let ids):
            let existingTYV = Set(nextTYV.storedTYVRecords.map(\.id))
            guard ids.allSatisfy({ existingTYV.contains($0) }) else { throw AppTYVError.notTYVFound }
            var toDeleteTYV = Set(ids)
            for idTYV in ids {
                if let recordTYV = nextTYV.storedTYVRecords.first(where: { $0.id == idTYV }), recordTYV.isFolder {
                    toDeleteTYV.formUnion(nextTYV.descendantIDsTYV(ofTYVFolder: idTYV))
                }
            }
            nextTYV.storedTYVRecords.removeAll { toDeleteTYV.contains($0.id) }

        case .moveTYVRecords(let ids, let parentTYVID):
            let existingTYV = Set(nextTYV.storedTYVRecords.map(\.id))
            guard ids.allSatisfy({ existingTYV.contains($0) }) else { throw AppTYVError.notTYVFound }
            if let parentTYVID {
                guard let targetTYV = nextTYV.storedTYVRecords.first(where: { $0.id == parentTYVID }), targetTYV.isFolder else {
                    throw AppTYVError.invalidTYVTarget
                }
                for idTYV in ids {
                    guard idTYV != parentTYVID else { throw AppTYVError.cannotNestTYVFolder }
                    if let recordTYV = nextTYV.storedTYVRecords.first(where: { $0.id == idTYV }), recordTYV.isFolder,
                       nextTYV.descendantIDsTYV(ofTYVFolder: idTYV).contains(parentTYVID) {
                        throw AppTYVError.cannotNestTYVFolder
                    }
                }
            }
            for indexTYV in nextTYV.storedTYVRecords.indices where ids.contains(nextTYV.storedTYVRecords[indexTYV].id) {
                nextTYV.storedTYVRecords[indexTYV].parentID = parentTYVID
                nextTYV.storedTYVRecords[indexTYV].updatedAt = Date()
            }

        case .addTYVTag(let tagTYV):
            let nameTYV = tagTYV.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !nameTYV.isEmpty else { throw AppTYVError.emptyTYVTitle }
            if !nextTYV.storedTYVTags.contains(where: { $0.name == nameTYV }) {
                nextTYV.storedTYVTags.append(.init(id: tagTYV.id, name: nameTYV, createdAt: tagTYV.createdAt))
            }

        case .deleteTYVTag(let tagTYVID):
            guard let tagTYV = nextTYV.storedTYVTags.first(where: { $0.id == tagTYVID }) else { throw AppTYVError.notTYVFound }
            nextTYV.storedTYVTags.removeAll { $0.id == tagTYVID }
            for indexTYV in nextTYV.storedTYVRecords.indices {
                nextTYV.storedTYVRecords[indexTYV].tags.removeAll { $0 == tagTYV.name }
            }

        case .setTYVPageOrder(let documentTYVID, let pageOrderTYV):
            guard let indexTYV = nextTYV.storedTYVRecords.firstIndex(where: { $0.id == documentTYVID }) else {
                throw AppTYVError.notTYVFound
            }
            let pagesTYV = nextTYV.storedTYVRecords[indexTYV].pages
            guard Set(pageOrderTYV) == Set(pagesTYV.map(\.id)), pageOrderTYV.count == pagesTYV.count else {
                throw AppTYVError.corruptTYVData
            }
            nextTYV.storedTYVRecords[indexTYV].pages = pageOrderTYV.compactMap { idTYV in
                pagesTYV.first { $0.id == idTYV }
            }
            nextTYV.storedTYVRecords[indexTYV].updatedAt = Date()

        case .replaceTYVPages(let documentTYVID, let pagesTYV):
            guard let indexTYV = nextTYV.storedTYVRecords.firstIndex(where: { $0.id == documentTYVID }) else {
                throw AppTYVError.notTYVFound
            }
            nextTYV.storedTYVRecords[indexTYV].pages = pagesTYV
            nextTYV.storedTYVRecords[indexTYV].updatedAt = Date()
        }
        return nextTYV
    }

    static func sortTYVDocuments(_ documentsTYV: [RecordTYVDocument], byTYV sortTYV: RecordTYVSortOption) -> [RecordTYVDocument] {
        switch sortTYV {
        case .nameAscending:
            documentsTYV.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .nameDescending:
            documentsTYV.sorted { $0.name.localizedStandardCompare($1.name) == .orderedDescending }
        case .dateAscending:
            documentsTYV.sorted { $0.date < $1.date }
        case .dateDescending:
            documentsTYV.sorted { $0.date > $1.date }
        }
    }

    /// 标签串以英文逗号分隔，与需求中的数据轴一致。
    static func tagsTYV(fromTYV joinedTYV: String) -> [String] {
        joinedTYV.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    static func joinedTYV(fromTYV tagsTYV: [String]) -> String {
        tagsTYV.joined(separator: ",")
    }

    static func isTYVDegenerateQuad(_ pointsTYV: [RecordTYVPoint]) -> Bool {
        guard pointsTYV.count == 4 else { return true }
        let firstThreeTYV = pointsTYV.prefix(3)
        let minXTYV = firstThreeTYV.map(\.x).min() ?? 0
        let maxXTYV = firstThreeTYV.map(\.x).max() ?? 0
        let minYTYV = firstThreeTYV.map(\.y).min() ?? 0
        let maxYTYV = firstThreeTYV.map(\.y).max() ?? 0
        let lastTYV = pointsTYV[3]
        let dxTYV = max(minXTYV - lastTYV.x, 0, lastTYV.x - maxXTYV)
        let dyTYV = max(minYTYV - lastTYV.y, 0, lastTYV.y - maxYTYV)
        return dxTYV < 0.2 && dyTYV < 0.2
    }

    static func defaultQuadTYV(fromGalleryTYV: Bool) -> [RecordTYVPoint] {
        fromGalleryTYV ? RecordTYVPoint.unitSquare : RecordTYVPoint.insetSquare
    }

    static func serializedQuadTYV(_ pointsTYV: [RecordTYVPoint]) -> String {
        pointsTYV.map { String(format: "%.2f,%.2f", $0.x, $0.y) }.joined(separator: " ")
    }

    static func parseTYVQuad(_ stringTYV: String) -> [RecordTYVPoint]? {
        let pointsTYV = stringTYV.split(separator: " ").compactMap { pairTYV -> RecordTYVPoint? in
            let partsTYV = pairTYV.split(separator: ",")
            guard partsTYV.count == 2, let xTYV = Double(partsTYV[0]), let yTYV = Double(partsTYV[1]) else { return nil }
            return RecordTYVPoint(x: xTYV, y: yTYV)
        }
        return pointsTYV.count == 4 ? pointsTYV : nil
    }
}
