// Architecture: FunctionalCoreShell
// Layer: Networking
import Foundation
import CryptoKit
import CommonCrypto
import Security

// MARK: - 打点（AI 问答事件 60301–60313）

enum AnalyticsTYV {
    private static let queueTYV = DispatchQueue(label: "tyv.analytics")
    nonisolated(unsafe) private static var recordsTYV: [[String: Any]] = []

    static func logTYV(eventIDTYV: Int, nameTYV: String, paramsTYV: [String: Any] = [:]) {
        var payloadTYV = paramsTYV
        payloadTYV["event_id"] = eventIDTYV
        payloadTYV["event_name"] = nameTYV
        payloadTYV["ts"] = Int(Date().timeIntervalSince1970)
        queueTYV.async {
            recordsTYV.append(payloadTYV)
            if recordsTYV.count > 500 { recordsTYV.removeFirst(recordsTYV.count - 500) }
            if let dataTYV = try? JSONSerialization.data(withJSONObject: recordsTYV, options: [.prettyPrinted]) {
                let urlTYV = TYVLocations.supportDirectoryURL.appendingPathComponent("analytics.json")
                try? dataTYV.write(to: urlTYV, options: .atomic)
            }
        }
    }
}

// MARK: - GUID 持久化

enum GuidTYVStore {
    private static let serviceTYV = "com.scan.convert.halo.guid"
    private static let accountTYV = "third_party_guid"

    static func currentTYV() -> String {
        if let existingTYV = readKeychainTYV() { return existingTYV }
        let newTYV = UUID().uuidString
        _ = saveKeychainTYV(newTYV)
        return newTYV
    }

    private static func readKeychainTYV() -> String? {
        let queryTYV: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceTYV,
            kSecAttrAccount as String: accountTYV,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var itemTYV: CFTypeRef?
        guard SecItemCopyMatching(queryTYV as CFDictionary, &itemTYV) == errSecSuccess,
              let dataTYV = itemTYV as? Data,
              let valueTYV = String(data: dataTYV, encoding: .utf8), !valueTYV.isEmpty else { return nil }
        return valueTYV
    }

    private static func saveKeychainTYV(_ valueTYV: String) -> Bool {
        let deleteTYV: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceTYV,
            kSecAttrAccount as String: accountTYV
        ]
        SecItemDelete(deleteTYV as CFDictionary)
        let addTYV: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceTYV,
            kSecAttrAccount as String: accountTYV,
            kSecValueData as String: Data(valueTYV.utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        return SecItemAdd(addTYV as CFDictionary, nil) == errSecSuccess
    }
}

// MARK: - 会话与消息持久化（独立于文档库）

struct ChatConversationTYV: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var uid: String
    var conversationType: String
    var lastMessage: String
    var createdDate: Date
    var updatedDate: Date
    var isAnswering: Bool
}

struct ChatMessageTYV: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var uid: String
    var conversationId: UUID
    var parentMessageId: UUID?
    var createdDate: Date
    var sender: Int // 1 = 用户, 2 = 助手
    var type: Int // 1 = 文本
    var text: String
    var status: Int // 0 = 完成, 1 = 生成中, 2 = 失败
}

actor ChatTYVStore {
    private let urlTYV: URL

    init(urlTYV: URL = TYVLocations.chatHistoryURL) {
        self.urlTYV = urlTYV
    }

    private struct EnvelopeTYV: Codable {
        var conversations: [ChatConversationTYV]
        var messages: [ChatMessageTYV]
    }

    private func loadTYV() -> EnvelopeTYV {
        guard let dataTYV = try? Data(contentsOf: urlTYV),
              let envelopeTYV = try? JSONDecoder.tyvDecoder.decode(EnvelopeTYV.self, from: dataTYV) else {
            return EnvelopeTYV(conversations: [], messages: [])
        }
        return envelopeTYV
    }

    private func saveTYV(_ envelopeTYV: EnvelopeTYV) {
        if let dataTYV = try? JSONEncoder.tyvEncoder.encode(envelopeTYV) {
            try? dataTYV.write(to: urlTYV, options: .atomic)
        }
    }

    func loadConversationsTYV() -> [ChatConversationTYV] {
        loadTYV().conversations.sorted { $0.createdDate > $1.createdDate }
    }

    func loadMessagesTYV(conversationIdTYV: UUID) -> [ChatMessageTYV] {
        loadTYV().messages.filter { $0.conversationId == conversationIdTYV }.sorted { $0.createdDate < $1.createdDate }
    }

    func userMessageCountTYV() -> Int {
        loadTYV().messages.filter { $0.sender == 1 }.count
    }

    func saveConversationTYV(_ conversationTYV: ChatConversationTYV) {
        var envelopeTYV = loadTYV()
        if let indexTYV = envelopeTYV.conversations.firstIndex(where: { $0.id == conversationTYV.id }) {
            envelopeTYV.conversations[indexTYV] = conversationTYV
        } else {
            envelopeTYV.conversations.append(conversationTYV)
        }
        saveTYV(envelopeTYV)
    }

    func saveMessageTYV(_ messageTYV: ChatMessageTYV) {
        var envelopeTYV = loadTYV()
        if let indexTYV = envelopeTYV.messages.firstIndex(where: { $0.id == messageTYV.id }) {
            envelopeTYV.messages[indexTYV] = messageTYV
        } else {
            envelopeTYV.messages.append(messageTYV)
        }
        saveTYV(envelopeTYV)
    }

    func deleteConversationsTYV(_ idsTYV: Set<UUID>) {
        var envelopeTYV = loadTYV()
        envelopeTYV.conversations.removeAll { idsTYV.contains($0.id) }
        let validIdsTYV = Set(envelopeTYV.conversations.map(\.id))
        envelopeTYV.messages.removeAll { !validIdsTYV.contains($0.conversationId) }
        saveTYV(envelopeTYV)
    }
}

enum AskAIToolTYV: String, CaseIterable, Identifiable {
    case general, summarize, simplify, anyRequest, checkForLogic, makeShorter, finishWriting

    var id: String { rawValue }

    var titleTYV: String {
        switch self {
        case .general: "AI 问答"
        case .summarize: "摘要"
        case .simplify: "精简"
        case .anyRequest: "任意提问"
        case .checkForLogic: "检查逻辑"
        case .makeShorter: "缩短"
        case .finishWriting: "润色完成"
        }
    }

    var historyTitleTYV: String {
        switch self {
        case .general: "AI 问答"
        case .summarize: "总结"
        case .simplify: "精简"
        case .anyRequest: "任意提问"
        case .checkForLogic: "检查逻辑"
        case .makeShorter: "缩短"
        case .finishWriting: "润色完成"
        }
    }

    var promptTYV: String {
        switch self {
        case .general: ""
        case .summarize: "请用简洁的中文总结以下文档的核心要点。"
        case .simplify: "请把以下文档内容精简成更容易理解的要点。"
        case .anyRequest: "请重写以下文档的主题内容，保留关键信息。"
        case .checkForLogic: "请检查以下文档内容的逻辑是否清晰，指出可能的问题并给出修改建议。"
        case .makeShorter: "请在保留关键信息的前提下，把以下文档内容改写得更简短。"
        case .finishWriting: "请补全并润色以下文档内容，使其表达更完整、更专业。"
        }
    }

    var codeTYV: Int {
        self == .general ? 42 : 0
    }
}
