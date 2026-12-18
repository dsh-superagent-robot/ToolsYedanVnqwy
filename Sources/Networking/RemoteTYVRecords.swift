// Architecture: FunctionalCoreShell
// Layer: Networking
import Foundation
import CryptoKit
import CommonCrypto

// MARK: - 配置接口与解密

struct ThirdPartyConfigTYV: Sendable {
    let providerTYV: String
    let apiKeyTYV: String
    let modelTYV: String
}

enum AskAIErrorTYV: Error, LocalizedError {
    case configFetchTYV(String)
    case decryptTYV
    case invalidResponseTYV(String)
    case networkTYV(String)
    case sseTYV(String)
    case emptyContentTYV
    case cancelledTYV
    case uploadTYV(String)

    var errorDescription: String? {
        switch self {
        case .configFetchTYV(let detail): "配置获取失败：\(detail)"
        case .decryptTYV: "配置解密失败"
        case .invalidResponseTYV(let detail): "技术问题：\(detail)"
        case .networkTYV(let detail): "网络较弱：\(detail)"
        case .sseTYV(let detail): "连接中断：\(detail)"
        case .emptyContentTYV: "技术问题：未返回有效回答"
        case .cancelledTYV: "已取消"
        case .uploadTYV(let detail): "上传失败：\(detail)"
        }
    }

    var stageTYV: String {
        switch self {
        case .configFetchTYV, .decryptTYV: "token"
        case .networkTYV: "network"
        case .sseTYV: "sse"
        case .emptyContentTYV: "response"
        case .uploadTYV: "upload"
        case .invalidResponseTYV: "network"
        case .cancelledTYV: "network"
        }
    }
}

enum AESDecryptTYV {
    static func decryptConfigTYV(rawTYV: String) throws -> [String: Any] {
        let bytesTYV = Array(rawTYV.utf8)
        guard bytesTYV.count > 32 else { throw AskAIErrorTYV.decryptTYV }
        let keyTYV = Data(bytesTYV[0..<32])
        let ivTYV = keyTYV.prefix(16)
        let base64StringTYV = String(bytes: bytesTYV[32...], encoding: .utf8) ?? ""
        let trimmedTYV = base64StringTYV.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let cipherTextTYV = Data(base64Encoded: trimmedTYV, options: [.ignoreUnknownCharacters]) else {
            throw AskAIErrorTYV.decryptTYV
        }
        guard let plainDataTYV = decryptTYV(ciphertextTYV: cipherTextTYV, keyTYV: keyTYV, ivTYV: Data(ivTYV)),
              let jsonTYV = try? JSONSerialization.jsonObject(with: plainDataTYV) as? [String: Any] else {
            throw AskAIErrorTYV.decryptTYV
        }
        return jsonTYV
    }

    static func decryptTYV(ciphertextTYV: Data, keyTYV: Data, ivTYV: Data) -> Data? {
        var outputTYV = Data(count: ciphertextTYV.count + kCCBlockSizeAES128)
        let outputLengthTYV = outputTYV.count
        var numBytesDecryptedTYV = 0
        let statusTYV = ciphertextTYV.withUnsafeBytes { cipherBytesTYV -> CCCryptorStatus in
            guard let cipherBaseTYV = cipherBytesTYV.bindMemory(to: UInt8.self).baseAddress else { return -1 }
            return outputTYV.withUnsafeMutableBytes { outputBytesTYV -> CCCryptorStatus in
                guard let outputBaseTYV = outputBytesTYV.bindMemory(to: UInt8.self).baseAddress else { return -1 }
                return keyTYV.withUnsafeBytes { keyBytesTYV -> CCCryptorStatus in
                    guard let keyBaseTYV = keyBytesTYV.bindMemory(to: UInt8.self).baseAddress else { return -1 }
                    return ivTYV.withUnsafeBytes { ivBytesTYV -> CCCryptorStatus in
                        guard let ivBaseTYV = ivBytesTYV.bindMemory(to: UInt8.self).baseAddress else { return -1 }
                        return CCCrypt(CCOperation(kCCDecrypt), CCAlgorithm(kCCAlgorithmAES),
                                       CCOptions(kCCOptionPKCS7Padding), keyBaseTYV, kCCKeySizeAES256,
                                       ivBaseTYV, cipherBaseTYV, ciphertextTYV.count,
                                       outputBaseTYV, outputLengthTYV, &numBytesDecryptedTYV)
                    }
                }
            }
        }
        guard statusTYV == kCCSuccess else { return nil }
        outputTYV.removeSubrange(numBytesDecryptedTYV..<outputTYV.count)
        return outputTYV
    }
}

struct RemoteTYVConfigClient: Sendable {
    let hostTYV: String

    init(hostTYV: String = "47.237.120.23") {
        self.hostTYV = hostTYV
    }

    func fetchTYV(typeTYV: String = "deepseek") async throws -> ThirdPartyConfigTYV {
        guard let urlTYV = URL(string: "http://\(hostTYV):8089/common/security/third-party/config/\(typeTYV)") else {
            throw AskAIErrorTYV.configFetchTYV("invalid url")
        }
        let guidTYV = GuidTYVStore.currentTYV()
        let tsTYV = String(Int(Date().timeIntervalSince1970))
        let signTYV = md5TYV(guidTYV.trimmingCharacters(in: .whitespacesAndNewlines) + tsTYV.trimmingCharacters(in: .whitespacesAndNewlines))
        var requestTYV = URLRequest(url: urlTYV, timeoutInterval: 20)
        requestTYV.httpMethod = "POST"
        requestTYV.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestTYV.httpBody = try JSONSerialization.data(withJSONObject: ["guid": guidTYV, "ts": tsTYV, "sign": signTYV])
        let (dataTYV, responseTYV) = try await URLSession.shared.data(for: requestTYV)
        guard let httpTYV = responseTYV as? HTTPURLResponse, (200..<300).contains(httpTYV.statusCode) else {
            throw AskAIErrorTYV.configFetchTYV("HTTP error")
        }
        guard let rawTYV = String(data: dataTYV, encoding: .utf8) else {
            throw AskAIErrorTYV.configFetchTYV("empty body")
        }
        let trimmedTYV = rawTYV.trimmingCharacters(in: .whitespacesAndNewlines)
        var jsonTYV: [String: Any]
        if trimmedTYV.hasPrefix("{") {
            guard let parsedTYV = try? JSONSerialization.jsonObject(with: dataTYV) as? [String: Any] else {
                throw AskAIErrorTYV.configFetchTYV("invalid json")
            }
            jsonTYV = parsedTYV
        } else {
            jsonTYV = try AESDecryptTYV.decryptConfigTYV(rawTYV: rawTYV)
        }
        let codeTYV = jsonTYV["code"] as? Int ?? -1
        guard codeTYV == 0 else {
            throw AskAIErrorTYV.configFetchTYV(jsonTYV["msg"] as? String ?? "code \(codeTYV)")
        }
        guard let dataTYV = jsonTYV["data"] as? [String: Any],
              let providerTYV = dataTYV["thirty_party_provider"] as? String,
              let apiKeyTYV = dataTYV["thirty_party_api_key"] as? String,
              let modelTYV = dataTYV["thirty_party_default_model"] as? String,
              !providerTYV.isEmpty, !apiKeyTYV.isEmpty, !modelTYV.isEmpty else {
            throw AskAIErrorTYV.configFetchTYV("missing provider/api key/model")
        }
        return ThirdPartyConfigTYV(providerTYV: providerTYV, apiKeyTYV: apiKeyTYV, modelTYV: modelTYV)
    }

    private func md5TYV(_ valueTYV: String) -> String {
        let digestTYV = Insecure.MD5.hash(data: Data(valueTYV.utf8))
        return digestTYV.map { String(format: "%02x", $0) }.joined()
    }
}

// MARK: - 问答流式请求

enum ChatRoleTYV: String, Codable, Sendable {
    case system, user, assistant
}

struct ChatMessagePayloadTYV: Sendable {
    let roleTYV: ChatRoleTYV
    let contentTYV: String
}

struct ChatStreamResultTYV: Sendable {
    let contentTYV: String
    let reasoningTYV: String
    let finishReasonTYV: String?
    let maxTokensTYV: Int
}

struct RemoteTYVChatClient: Sendable {
    let configClientTYV: RemoteTYVConfigClient

    init(hostTYV: String = "47.237.120.23") {
        self.configClientTYV = RemoteTYVConfigClient(hostTYV: hostTYV)
    }

    func fetchConfigTYV() async throws -> ThirdPartyConfigTYV {
        do {
            return try await configClientTYV.fetchTYV(typeTYV: "deepseek")
        } catch let error as AskAIErrorTYV {
            throw error
        } catch {
            throw AskAIErrorTYV.configFetchTYV(error.localizedDescription)
        }
    }

    /// 发起 Chat Completions 流式请求；空正文且 finish_reason=length 时翻倍 max_tokens 重试一次。
    func streamTYV(messagesTYV: [ChatMessagePayloadTYV], configTYV: ThirdPartyConfigTYV, maxTokensTYV: Int = 8192) async throws -> ChatStreamResultTYV {
        var budgetTYV = maxTokensTYV
        var attemptsTYV = 0
        while true {
            attemptsTYV += 1
            let resultTYV = try await performStreamTYV(messagesTYV: messagesTYV, configTYV: configTYV, maxTokensTYV: budgetTYV)
            let trimmedContentTYV = resultTYV.contentTYV.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmedContentTYV.isEmpty {
                return resultTYV
            }
            if resultTYV.finishReasonTYV == "length" && attemptsTYV < 2 && budgetTYV < 16384 {
                budgetTYV *= 2
                continue
            }
            throw AskAIErrorTYV.emptyContentTYV
        }
    }

    private func performStreamTYV(messagesTYV: [ChatMessagePayloadTYV], configTYV: ThirdPartyConfigTYV, maxTokensTYV: Int) async throws -> ChatStreamResultTYV {
        guard let urlTYV = URL(string: configTYV.providerTYV) else {
            throw AskAIErrorTYV.invalidResponseTYV("invalid provider url")
        }
        var requestTYV = URLRequest(url: urlTYV, timeoutInterval: 120)
        requestTYV.httpMethod = "POST"
        requestTYV.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestTYV.setValue("Bearer \(configTYV.apiKeyTYV)", forHTTPHeaderField: "Authorization")
        requestTYV.setValue("text/event-stream", forHTTPHeaderField: "Accept")
        let bodyTYV: [String: Any] = [
            "model": configTYV.modelTYV,
            "stream": true,
            "max_tokens": maxTokensTYV,
            "messages": messagesTYV.map { ["role": $0.roleTYV.rawValue, "content": $0.contentTYV] }
        ]
        requestTYV.httpBody = try JSONSerialization.data(withJSONObject: bodyTYV)

        let sessionTYV = URLSession(configuration: .ephemeral)
        let (bytesTYV, responseTYV) = try await sessionTYV.bytes(for: requestTYV)
        guard let httpTYV = responseTYV as? HTTPURLResponse else {
            throw AskAIErrorTYV.invalidResponseTYV("no http response")
        }
        guard (200..<300).contains(httpTYV.statusCode) else {
            throw AskAIErrorTYV.invalidResponseTYV("HTTP \(httpTYV.statusCode)")
        }

        var bufferTYV: [UInt8] = []
        var dataLinesTYV: [String] = []
        var contentTYV = ""
        var reasoningTYV = ""
        var finishReasonTYV: String? = nil
        var sawDoneTYV = false

        func handleEventTYV(_ dataTYV: String) {
            let trimmedTYV = dataTYV.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmedTYV.isEmpty { return }
            if trimmedTYV == "[DONE]" {
                sawDoneTYV = true
                return
            }
            guard let jsonDataTYV = trimmedTYV.data(using: .utf8),
                  let objectTYV = try? JSONSerialization.jsonObject(with: jsonDataTYV) as? [String: Any],
                  let choicesTYV = objectTYV["choices"] as? [[String: Any]] else { return }
            for choiceTYV in choicesTYV {
                if let deltaTYV = choiceTYV["delta"] as? [String: Any] {
                    if let reasoningDeltaTYV = deltaTYV["reasoning_content"] as? String {
                        reasoningTYV += reasoningDeltaTYV
                    }
                    if let contentDeltaTYV = deltaTYV["content"] as? String {
                        contentTYV += contentDeltaTYV
                    }
                }
                if let finishTYV = choiceTYV["finish_reason"] as? String {
                    finishReasonTYV = finishTYV
                }
            }
        }

        do {
            for try await byteTYV in bytesTYV {
                if byteTYV != 0x0A {
                    bufferTYV.append(byteTYV)
                    continue
                }
                if bufferTYV.last == 0x0D { bufferTYV.removeLast() }
                let lineTYV = String(decoding: bufferTYV, as: UTF8.self)
                bufferTYV.removeAll(keepingCapacity: true)
                if lineTYV.isEmpty {
                    if !dataLinesTYV.isEmpty {
                        handleEventTYV(dataLinesTYV.joined(separator: "\n"))
                        dataLinesTYV.removeAll()
                    }
                } else if lineTYV.hasPrefix("data:") {
                    var payloadTYV = String(lineTYV.dropFirst(5))
                    if payloadTYV.hasPrefix(" ") { payloadTYV.removeFirst() }
                    dataLinesTYV.append(payloadTYV)
                } else if lineTYV.hasPrefix(":") {
                    continue
                }
            }
        } catch {
            if Task.isCancelled { throw AskAIErrorTYV.cancelledTYV }
            throw AskAIErrorTYV.sseTYV(error.localizedDescription)
        }
        if !bufferTYV.isEmpty {
            let lineTYV = String(decoding: bufferTYV, as: UTF8.self)
            if lineTYV.hasPrefix("data:") {
                var payloadTYV = String(lineTYV.dropFirst(5))
                if payloadTYV.hasPrefix(" ") { payloadTYV.removeFirst() }
                dataLinesTYV.append(payloadTYV)
            }
        }
        if !dataLinesTYV.isEmpty {
            handleEventTYV(dataLinesTYV.joined(separator: "\n"))
        }
        guard sawDoneTYV || finishReasonTYV != nil else {
            throw AskAIErrorTYV.sseTYV("stream closed before completion")
        }
        // 诊断信息只记录长度与结束原因，不记录正文。
        print("[AskAI] max_tokens=\(maxTokensTYV) finish_reason=\(finishReasonTYV ?? "nil") reasoningChars=\(reasoningTYV.count) contentChars=\(contentTYV.count)")
        return ChatStreamResultTYV(contentTYV: contentTYV, reasoningTYV: reasoningTYV, finishReasonTYV: finishReasonTYV, maxTokensTYV: maxTokensTYV)
    }
}

