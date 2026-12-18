// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import UIKit
import AVFoundation
import PDFKit

struct AskAITYVView: View {
    let initialSourceTYV: AskAISourceTYV?
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions

    @State private var stageTYV = 0 // 0 来源, 1 加载, 2 选页, 3 对话
    @State private var selectedSourceTYV: AskAISourceTYV?
    @State private var showDocumentPickerTYV = false
    @State private var showPhotoPickerTYV = false
    @State private var showFilePickerTYV = false
    @State private var showCameraTYV = false
    @State private var selectedDocumentTYV: RecordTYVDocument?
    @State private var selectedPageIDsTYV: Set<UUID> = []
    @State private var contextTextTYV = ""
    @State private var selectedImageTYV: UIImage?
    @State private var showImagePreviewTYV = false

    @State private var conversationTYV: ChatConversationTYV?
    @State private var messagesTYV: [ChatMessageTYV] = []
    @State private var inputTextTYV = ""
    @State private var isStreamingTYV = false
    @State private var reasoningTextTYV = ""
    @State private var deepThinkingTYV = false
    @State private var toolTYV: AskAIToolTYV = .general
    @State private var errorTextTYV: String?
    @State private var showHistoryTYV = false
    @State private var limitAlertTYV = false
    @State private var showedPurchaseThisSessionTYV = false
    @State private var showChangeDocumentTYV = false
    @State private var currentTaskTYV: Task<Void, Never>?
    @State private var lastUserTextTYV = ""

    private let storeTYV = ChatTYVStore()
    private let clientTYV = RemoteTYVChatClient()

    var body: some View {
        ZStack {
            Color.tyvPageBackground.ignoresSafeArea()
            switch stageTYV {
            case 0:
                sourceSelectionTYV
            case 1:
                loadingViewTYV
            case 2:
                pageSelectionTYV
            default:
                chatViewTYV
            }
        }
        .onAppear {
            AnalyticsTYV.logTYV(eventIDTYV: 60302, nameTYV: "ai_chat_page_view")
            if let initialSourceTYV {
                selectedSourceTYV = initialSourceTYV
                handleSourceTYV(initialSourceTYV)
            }
        }
        .onDisappear { currentTaskTYV?.cancel() }
        .sheet(isPresented: $showDocumentPickerTYV) {
            documentPickerTYV
        }
        .sheet(isPresented: $showPhotoPickerTYV) {
            PhotoLibraryPickerTYV(maxSelectionTYV: 1) { imagesTYV in
                showPhotoPickerTYV = false
                if let imageTYV = imagesTYV.first {
                    AnalyticsTYV.logTYV(eventIDTYV: 60305, nameTYV: "ai_chat_image_select")
                    selectedImageTYV = imageTYV
                    prepareFromImageTYV(imageTYV)
                }
            } onCancelTYV: { showPhotoPickerTYV = false }
        }
        .sheet(isPresented: $showFilePickerTYV) {
            DocumentFilePickerTYV { urlsTYV in
                showFilePickerTYV = false
                if let urlTYV = urlsTYV.first { prepareFromFileTYV(urlTYV) }
            } onCancelTYV: { showFilePickerTYV = false }
        }
        .fullScreenCover(isPresented: $showCameraTYV) {
            ScannerTYVView(modeTYV: .single) { imagesTYV in
                showCameraTYV = false
                if let imageTYV = imagesTYV.first {
                    AnalyticsTYV.logTYV(eventIDTYV: 60305, nameTYV: "ai_chat_image_select")
                    selectedImageTYV = imageTYV
                    prepareFromImageTYV(imageTYV)
                }
            } onCancelTYV: { showCameraTYV = false }
        }
        .sheet(isPresented: $showHistoryTYV) {
            ChatHistoryTYVView(storeTYV: storeTYV) { conversationTYV in
                loadConversationTYV(conversationTYV)
                showHistoryTYV = false
            }
            .environmentObject(modelTYV)
        }
        .fullScreenCover(isPresented: $showImagePreviewTYV) {
            if let selectedImageTYV {
                ZStack {
                    Color.black.ignoresSafeArea()
                    Image(uiImage: selectedImageTYV).resizable().aspectRatio(contentMode: .fit)
                    VStack {
                        HStack {
                            Spacer()
                            Button { showImagePreviewTYV = false } label: {
                                Image(systemName: "xmark").foregroundStyle(.white).padding(16)
                            }
                        }
                        Spacer()
                    }
                }
            }
        }
         .alert("已达到免费额度上限！", isPresented: $limitAlertTYV) {
            Button("以后再说", role: .cancel) {}
            Button("升级") {
                onCloseTYV()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    actionsTYV.openPaywallTYV(sourceTYV: "ask_ai")
                }
            }
        } message: {
            Text("升级 Pro 版本可继续提问。")
        }
         .alert("要使用其他文档开始新对话吗？", isPresented: $showChangeDocumentTYV) {
            Button("取消", role: .cancel) {}
            Button("确定") {
                saveCurrentConversationTYV(endedTYV: true)
                stageTYV = 0
                contextTextTYV = ""
                messagesTYV = []
                conversationTYV = nil
            }
        } message: {
            Text("当前对话将保存到历史记录")
        }
    }

    // MARK: - 来源选择

    private var sourceSelectionTYV: some View {
        ZStack {
            Color.tyvPageBackground.ignoresSafeArea()
            VStack(spacing: 24) {
                HStack {
                    Spacer()
                    TYVCloseButton { onCloseTYV() }
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                Spacer()
                VStack(spacing: 8) {
                    Image(systemName: "sparkles").font(.system(size: 36)).foregroundStyle(Color.tyvPrimary)
                    Text("AI 文档问答").font(.system(size: 24, weight: .bold)).foregroundStyle(Color.tyvTextPrimary)
                    Text("选择内容来源，AI 将基于文档内容回答问题").font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
                }
                HStack(spacing: 14) {
                    sourceBlockTYV(.camera)
                    sourceBlockTYV(.gallery)
                    sourceBlockTYV(.files)
                    sourceBlockTYV(.document)
                }
                .padding(.horizontal, 20)
                Text("相机与相册来源会先在设备本地识别文字，再作为问答上下文；文档来源直接读取文档文字。")
                    .font(.system(size: 10))
                    .foregroundStyle(Color.tyvTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                Spacer()
                Spacer()
            }
        }
    }

    private func sourceBlockTYV(_ sourceTYV: AskAISourceTYV) -> some View {
        Button {
            AnalyticsTYV.logTYV(eventIDTYV: 60301, nameTYV: "ai_chat_entry_click", paramsTYV: ["source": sourceTYV.rawValue])
            selectedSourceTYV = sourceTYV
            handleSourceTYV(sourceTYV)
        } label: {
            VStack(spacing: 10) {
                Image(systemName: sourceTYV.iconTYV)
                    .font(.system(size: 26, weight: .light))
                    .foregroundStyle(Color.tyvPrimary)
                    .frame(width: 62, height: 62)
                    .background(Circle().fill(Color.tyvPrimary.opacity(0.1)))
                Text(sourceTYV.titleTYV).font(.system(size: 12, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func handleSourceTYV(_ sourceTYV: AskAISourceTYV) {
        switch sourceTYV {
        case .camera:
            showCameraTYV = true
        case .gallery:
            showPhotoPickerTYV = true
        case .files:
            showFilePickerTYV = true
        case .document:
            showDocumentPickerTYV = true
        }
    }

    // MARK: - 文档选择

    private var documentPickerTYV: some View {
        NavigationStack {
            List {
                let documentsTYV = modelTYV.snapshotTYV.storedTYVRecords.filter { !$0.isFolder && !$0.pages.isEmpty }
                if documentsTYV.isEmpty {
                    Text("暂无可用于问答的文档").foregroundStyle(Color.tyvTextSecondary)
                }
                ForEach(documentsTYV) { documentTYV in
                    Button {
                        selectedDocumentTYV = documentTYV
                        showDocumentPickerTYV = false
                        if documentTYV.pages.count > 1 {
                            stageTYV = 2
                            selectedPageIDsTYV = Set(documentTYV.pages.prefix(5).map(\.id))
                        } else {
                            startPreparingFromDocumentTYV(documentTYV)
                        }
                    } label: {
                        HStack {
                            Image(systemName: "doc.text.fill").foregroundStyle(Color.tyvPrimary)
                            VStack(alignment: .leading) {
                                Text(documentTYV.name).foregroundStyle(Color.tyvTextPrimary).lineLimit(1)
                                Text("\(documentTYV.pageCountTYV) 页").font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(Color.tyvArrow)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("askai.doc")
                }
            }
            .navigationTitle("选择文档")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("取消") { showDocumentPickerTYV = false } } }
        }
    }

    // MARK: - 页选择

    private var pageSelectionTYV: some View {
        NavigationStack {
            VStack(spacing: 8) {
                HStack {
                    Text("最多选择 5 页用于 AI 问答").font(.system(size: 12)).foregroundStyle(Color.tyvTextPrimary)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color.tyvTagBackground))
                    Spacer()
                    Button {
                        if let documentTYV = selectedDocumentTYV {
                            let allIDsTYV = Set(documentTYV.pages.prefix(5).map(\.id))
                            selectedPageIDsTYV = selectedPageIDsTYV == allIDsTYV ? [] : allIDsTYV
                        }
                    } label: {
                        Text(selectedPageIDsTYV.count == min(5, selectedDocumentTYV?.pages.count ?? 0) ? "取消全选" : "全选")
                            .font(.system(size: 12, weight: .medium)).foregroundStyle(Color.tyvPrimary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                        ForEach(selectedDocumentTYV?.pages ?? []) { pageTYV in
                            Button {
                                if selectedPageIDsTYV.contains(pageTYV.id) {
                                    selectedPageIDsTYV.remove(pageTYV.id)
                                } else if selectedPageIDsTYV.count < 5 {
                                    selectedPageIDsTYV.insert(pageTYV.id)
                                }
                            } label: {
                                ZStack(alignment: .topTrailing) {
                                    PageThumbnailTYV(pageTYV: pageTYV)
                                        .frame(height: 180)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    TYVCheckbox(selectedTYV: selectedPageIDsTYV.contains(pageTYV.id)).padding(6)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(14)
                }
                Button("完成") {
                    if let documentTYV = selectedDocumentTYV {
                        let pagesTYV = documentTYV.pages.filter { selectedPageIDsTYV.contains($0.id) }
                        startPreparingTYV(pagesTYV: pagesTYV, documentTYV: documentTYV)
                    }
                }
                .buttonStyle(TYVPrimaryButtonStyle())
                .padding(.horizontal, 16).padding(.bottom, 12)
                .disabled(selectedPageIDsTYV.isEmpty)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("返回") { stageTYV = 0 } }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - 加载

    private var loadingViewTYV: some View {
        ZStack {
            Color.tyvAskBackground.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button { currentTaskTYV?.cancel(); onCloseTYV() } label: {
                        Image(systemName: "xmark").font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.black).frame(width: 40, height: 40)
                            .background(Circle().fill(Color.white))
                    }
                    Spacer()
                }
                .padding(.leading, 34).padding(.top, 16)
                Spacer()
                ZStack {
                    Circle().stroke(Color.tyvPrimary.opacity(0.15), lineWidth: 6).frame(width: 112, height: 112)
                    Circle().trim(from: 0.05, to: 0.7)
                        .stroke(Color.tyvPrimary, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .frame(width: 112, height: 112)
                        .rotationEffect(.degrees(loadingRotationTYV))
                    Image(systemName: "doc.text.magnifyingglass").font(.system(size: 34)).foregroundStyle(Color.tyvPrimary)
                }
                Text("正在分析文本").font(.system(size: 18, weight: .semibold)).foregroundStyle(.black).padding(.top, 22)
                Text("请不要离开当前页面").font(.system(size: 10.5, weight: .bold)).foregroundStyle(.black).padding(.top, 5)
                Spacer()
                Spacer()
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) { loadingRotationTYV = 360 }
        }
    }

    @State private var loadingRotationTYV = 0.0

    // MARK: - 对话

    private var chatViewTYV: some View {
        VStack(spacing: 0) {
            chatHeaderTYV
            ScrollViewReader { proxyTYV in
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        if messagesTYV.isEmpty {
                            greetingTYV
                        }
                        ForEach(messagesTYV) { messageTYV in
                            messageBubbleTYV(messageTYV)
                                .id(messageTYV.id)
                        }
                        if isStreamingTYV {
                            HStack(spacing: 8) {
                                ProgressView().scaleEffect(0.7)
                                Text("正在生成回答...").font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                            }
                            .padding(.horizontal, 16)
                        }
                        if deepThinkingTYV && !reasoningTextTYV.isEmpty {
                            reasoningBubbleTYV
                        }
                    }
                    .padding(.vertical, 12)
                }
                .onChange(of: messagesTYV.count) { _ in
                    if let lastTYV = messagesTYV.last {
                        withAnimation { proxyTYV.scrollTo(lastTYV.id, anchor: .bottom) }
                    }
                }
            }
            inputAreaTYV
        }
        .background(Color.tyvPageBackground.ignoresSafeArea())
    }

    private var chatHeaderTYV: some View {
        HStack(spacing: 12) {
            Button { onCloseTYV() } label: {
                Image(systemName: "chevron.left").font(.system(size: 17, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                    .frame(width: 34, height: 34).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("askai.close")
            VStack(alignment: .leading, spacing: 1) {
                Text("AI 问答").font(.system(size: 16, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                if let conversationTYV {
                    Text(conversationTYV.conversationType).font(.system(size: 10)).foregroundStyle(Color.tyvTextSecondary)
                }
            }
            Spacer()
            Button { showHistoryTYV = true } label: { Image(systemName: "clock.arrow.circlepath") }
                .buttonStyle(.plain)
            Button { showChangeDocumentTYV = true } label: { Image(systemName: "doc.badge.plus") }
                .buttonStyle(.plain)
        }
        .font(.system(size: 17))
        .foregroundStyle(Color.tyvTextPrimary)
        .padding(.horizontal, 14).padding(.vertical, 8)
        .background(Color.tyvPageBackground)
        .overlay(alignment: .bottom) { Rectangle().fill(Color.tyvSeparator).frame(height: 0.5) }
    }

    private var greetingTYV: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("我已读取你选择的文档内容，可以这样问：")
                .font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(AskAIToolTYV.allCases.filter { $0 != .general }) { toolItemTYV in
                    Button {
                        toolTYV = toolItemTYV
                        if !toolItemTYV.promptTYV.isEmpty {
                            inputTextTYV = toolItemTYV.promptTYV
                        }
                    } label: {
                        Text(toolItemTYV.historyTitleTYV)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color.tyvPrimary)
                            .frame(maxWidth: .infinity).frame(height: 36)
                            .background(RoundedRectangle(cornerRadius: 9).fill(Color.tyvTagBackground))
                    }
                    .buttonStyle(.plain)
                }
            }
            if let selectedImageTYV {
                Button { showImagePreviewTYV = true; AnalyticsTYV.logTYV(eventIDTYV: 60313, nameTYV: "ai_chat_image_preview") } label: {
                    Image(uiImage: selectedImageTYV).resizable().aspectRatio(contentMode: .fit)
                        .frame(height: 120).clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
    }

    private func messageBubbleTYV(_ messageTYV: ChatMessageTYV) -> some View {
        HStack {
            if messageTYV.sender == 1 { Spacer(minLength: 40) }
            VStack(alignment: .leading, spacing: 6) {
                Text(messageTYV.text)
                    .font(.system(size: 14))
                    .foregroundStyle(messageTYV.sender == 1 ? .white : Color.tyvTextPrimary)
                    .textSelection(.enabled)
                if messageTYV.sender == 2 && !isStreamingTYV {
                    HStack(spacing: 14) {
                        Button { copyAnswerTYV(messageTYV) } label: { Image(systemName: "doc.on.doc") }
                        Button { retryAnswerTYV() } label: { Image(systemName: "arrow.clockwise") }
                        Button { readAloudTYV(messageTYV.text) } label: { Image(systemName: "speaker.wave.2") }
                        Button { shareAnswerTYV(messageTYV.text) } label: { Image(systemName: "square.and.arrow.up") }
                    }
                    .font(.system(size: 12))
                    .foregroundStyle(Color.tyvTextSecondary)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(messageTYV.sender == 1 ? Color.tyvPrimary : Color.tyvCellBackground)
            )
            if messageTYV.sender == 2 { Spacer(minLength: 40) }
        }
        .padding(.horizontal, 16)
    }

    private var reasoningBubbleTYV: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("深度思考", systemImage: "brain")
                .font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
            Text(reasoningTextTYV).font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                .lineLimit(6)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.tyvTagBackground))
        .padding(.horizontal, 16)
    }

    private var inputAreaTYV: some View {
        VStack(spacing: 8) {
            HStack {
                Menu {
                    ForEach(AskAIToolTYV.allCases) { toolItemTYV in
                        Button(toolItemTYV.historyTitleTYV) {
                            toolTYV = toolItemTYV
                            if !toolItemTYV.promptTYV.isEmpty { inputTextTYV = toolItemTYV.promptTYV }
                        }
                    }
                } label: {
                    Image(systemName: "plus.circle").font(.system(size: 22)).foregroundStyle(Color.tyvPrimary)
                }
                TextField("输入你的问题", text: $inputTextTYV, axis: .vertical)
                    .font(.system(size: 14))
                    .lineLimit(1...4)
                    .accessibilityIdentifier("askai.input")
                    .padding(.horizontal, 10).padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.tyvCellBackground))
                Button { sendMessageTYV() } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(canSendTYV ? Color.tyvPrimary : Color.tyvArrow)
                }
                .buttonStyle(.plain)
                .disabled(!canSendTYV)
                .accessibilityIdentifier("askai.send")
            }
            .padding(.horizontal, 12)
            HStack {
                Toggle(isOn: Binding(get: { deepThinkingTYV }, set: { newValueTYV in
                    deepThinkingTYV = newValueTYV
                    AnalyticsTYV.logTYV(eventIDTYV: 60304, nameTYV: "ai_chat_deep_thinking_toggle", paramsTYV: ["enabled": newValueTYV])
                })) {
                    Text("深度思考").font(.system(size: 11))
                }
                .toggleStyle(.switch)
                .tint(Color.tyvPrimary)
                .labelsHidden()
                Text(deepThinkingTYV ? "深度思考已开启" : "深度思考").font(.system(size: 10)).foregroundStyle(Color.tyvTextSecondary)
                Spacer()
                if let errorTextTYV {
                    Text(errorTextTYV).font(.system(size: 10)).foregroundStyle(Color.tyvError).lineLimit(1)
                }
            }
            .padding(.horizontal, 14)
        }
        .padding(.vertical, 8)
        .background(Color.tyvPageBackground)
        .overlay(alignment: .top) { Rectangle().fill(Color.tyvSeparator).frame(height: 0.5) }
    }

    private var canSendTYV: Bool {
        !inputTextTYV.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isStreamingTYV
    }

    // MARK: - 内容准备

    private func prepareFromImageTYV(_ imageTYV: UIImage) {
        stageTYV = 1
        currentTaskTYV = Task {
            do {
                let textTYV = try await ImageTYVRenderer.recognizedTextTYV(inTYV: imageTYV, languageTYV: PreferencesTYV.ocrLanguageTYV)
                await MainActor.run {
                    contextTextTYV = textTYV.isEmpty ? "（图片中没有识别到文字）" : textTYV
                    stageTYV = 3
                    startConversationTYV(toolTYV: .general)
                }
            } catch {
                await MainActor.run {
                    contextTextTYV = "（图片内容解析失败）"
                    stageTYV = 3
                    startConversationTYV(toolTYV: .general)
                }
            }
        }
    }

    private func prepareFromFileTYV(_ urlTYV: URL) {
        stageTYV = 1
        currentTaskTYV = Task {
            let scopedTYV = urlTYV.startAccessingSecurityScopedResource()
            defer { if scopedTYV { urlTYV.stopAccessingSecurityScopedResource() } }
            var textTYV = ""
            if urlTYV.pathExtension.lowercased() == "pdf", let documentTYV = PDFDocument(url: urlTYV) {
                for indexTYV in 0..<min(documentTYV.pageCount, 5) {
                    if let pageTYV = documentTYV.page(at: indexTYV), let imageTYV = pageTYV.thumbnail(of: CGSize(width: 1200, height: 1600), for: .mediaBox) as UIImage? {
                        textTYV += (try? await ImageTYVRenderer.recognizedTextTYV(inTYV: imageTYV, languageTYV: PreferencesTYV.ocrLanguageTYV)) ?? ""
                        textTYV += "\n"
                    }
                }
            } else if let imageTYV = UIImage(contentsOfFile: urlTYV.path) {
                textTYV = (try? await ImageTYVRenderer.recognizedTextTYV(inTYV: imageTYV, languageTYV: PreferencesTYV.ocrLanguageTYV)) ?? ""
            }
            await MainActor.run {
                contextTextTYV = textTYV.isEmpty ? "（文件内容解析失败）" : textTYV
                stageTYV = 3
                startConversationTYV(toolTYV: .general)
            }
        }
    }

    private func startPreparingFromDocumentTYV(_ documentTYV: RecordTYVDocument) {
        startPreparingTYV(pagesTYV: documentTYV.pages, documentTYV: documentTYV)
    }

    private func startPreparingTYV(pagesTYV: [RecordTYVPage], documentTYV: RecordTYVDocument) {
        stageTYV = 1
        currentTaskTYV = Task {
            var combinedTYV = ""
            for pageTYV in pagesTYV {
                if !pageTYV.recognizedText.isEmpty {
                    combinedTYV += pageTYV.recognizedText + "\n"
                } else if let imageTYV = ImageTYVRenderer.renderPageTYV(pageTYV: pageTYV) {
                    let textTYV = (try? await ImageTYVRenderer.recognizedTextTYV(inTYV: imageTYV, languageTYV: PreferencesTYV.ocrLanguageTYV)) ?? ""
                    combinedTYV += textTYV + "\n"
                }
            }
            await MainActor.run {
                contextTextTYV = combinedTYV.isEmpty ? "（文档中未识别到可用的文字）" : combinedTYV
                stageTYV = 3
                startConversationTYV(toolTYV: .summarize)
            }
        }
    }

    private func startConversationTYV(toolTYV: AskAIToolTYV) {
        guard conversationTYV == nil else { return }
        let conversationTYV = ChatConversationTYV(
            id: UUID(), uid: UUID().uuidString, conversationType: toolTYV.rawValue,
            lastMessage: "", createdDate: Date(), updatedDate: Date(), isAnswering: false
        )
        self.conversationTYV = conversationTYV
        Task { await storeTYV.saveConversationTYV(conversationTYV) }
    }

    // MARK: - 发送与流式

    private func sendMessageTYV() {
        let trimmedTYV = inputTextTYV.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTYV.isEmpty, !isStreamingTYV else { return }
        if !subscriptionTYV.isPremiumTYV {
            Task {
                let countTYV = await storeTYV.userMessageCountTYV()
                if countTYV >= PreferencesTYV.askAIFreeLimitTYV {
                    await MainActor.run {
                        if showedPurchaseThisSessionTYV {
                            errorTextTYV = "本次对话已结束，请开始新的对话。"
                        } else {
                            showedPurchaseThisSessionTYV = true
                            limitAlertTYV = true
                        }
                    }
                    return
                }
                await MainActor.run { performSendTYV(trimmedTYV) }
            }
            return
        }
        performSendTYV(trimmedTYV)
    }

    private func performSendTYV(_ textTYV: String) {
        guard let conversationTYV else { return }
        lastUserTextTYV = textTYV
        let toolForRequestTYV = toolTYV
        toolTYV = .general
        inputTextTYV = ""
        errorTextTYV = nil
        let userMessageTYV = ChatMessageTYV(
            id: UUID(), uid: UUID().uuidString, conversationId: conversationTYV.id, parentMessageId: messagesTYV.last?.id,
            createdDate: Date(), sender: 1, type: 1, text: textTYV, status: 0
        )
        messagesTYV.append(userMessageTYV)
        let assistantIDTYV = UUID()
        let assistantMessageTYV = ChatMessageTYV(
            id: assistantIDTYV, uid: UUID().uuidString, conversationId: conversationTYV.id, parentMessageId: userMessageTYV.id,
            createdDate: Date(), sender: 2, type: 1, text: "", status: 1
        )
        messagesTYV.append(assistantMessageTYV)
        isStreamingTYV = true
        reasoningTextTYV = ""
        AnalyticsTYV.logTYV(eventIDTYV: 60306, nameTYV: "ai_chat_send_click",
                           paramsTYV: ["model": "deepseek", "contentType": "text", "deepThinkingEnabled": deepThinkingTYV])

        let startDateTYV = Date()
        currentTaskTYV = Task {
            do {
                await storeTYV.saveMessageTYV(userMessageTYV)
                var conversationTYV = conversationTYV
                conversationTYV.lastMessage = textTYV
                conversationTYV.updatedDate = Date()
                conversationTYV.isAnswering = true
                await storeTYV.saveConversationTYV(conversationTYV)
                await MainActor.run { self.conversationTYV = conversationTYV }

                let configTYV = try await clientTYV.fetchConfigTYV()
                var payloadsTYV: [ChatMessagePayloadTYV] = []
                let systemTYV = """
                你是文档问答助手，只根据下面的文档内容回答用户问题；无法从文档得到答案时请明确说明。回答使用简体中文。
                --- 文档内容开始 ---
                \(String(contextTextTYV.prefix(12000)))
                --- 文档内容结束 ---
                """
                payloadsTYV.append(ChatMessagePayloadTYV(roleTYV: .system, contentTYV: systemTYV))
                let recentMessagesTYV = messagesTYV.filter { $0.status != 1 || $0.id == assistantIDTYV }.suffix(20)
                for messageTYV in recentMessagesTYV where !messageTYV.text.isEmpty {
                    payloadsTYV.append(ChatMessagePayloadTYV(roleTYV: messageTYV.sender == 1 ? .user : .assistant, contentTYV: messageTYV.text))
                }
                if !toolForRequestTYV.promptTYV.isEmpty {
                    payloadsTYV.append(ChatMessagePayloadTYV(roleTYV: .user, contentTYV: toolForRequestTYV.promptTYV))
                }
                let resultTYV = try await clientTYV.streamTYV(messagesTYV: payloadsTYV, configTYV: configTYV)
                await MainActor.run {
                    if let indexTYV = messagesTYV.firstIndex(where: { $0.id == assistantIDTYV }) {
                        messagesTYV[indexTYV].text = resultTYV.contentTYV
                        messagesTYV[indexTYV].status = 0
                    }
                    reasoningTextTYV = resultTYV.reasoningTYV
                    isStreamingTYV = false
                    var updatedConversationTYV = conversationTYV
                    updatedConversationTYV.lastMessage = resultTYV.contentTYV
                    updatedConversationTYV.updatedDate = Date()
                    updatedConversationTYV.isAnswering = false
                    self.conversationTYV = updatedConversationTYV
                    Task {
                        var messageTYV = assistantMessageTYV
                        messageTYV.text = resultTYV.contentTYV
                        messageTYV.status = 0
                        await storeTYV.saveMessageTYV(messageTYV)
                        await storeTYV.saveConversationTYV(updatedConversationTYV)
                    }
                    AnalyticsTYV.logTYV(eventIDTYV: 60307, nameTYV: "ai_chat_response_success",
                                       paramsTYV: ["model": "deepseek", "duration": Int(Date().timeIntervalSince(startDateTYV) * 1000)])
                }
            } catch {
                let askErrorTYV = error as? AskAIErrorTYV
                await MainActor.run {
                    isStreamingTYV = false
                    let messageTYV: String
                    switch askErrorTYV {
                    case .networkTYV: messageTYV = "Low Internet: 请检查网络连接后重试。"
                    case .sseTYV: messageTYV = "Connection Lost: 连接中断，可以重试。"
                    case .configFetchTYV, .decryptTYV: messageTYV = "Service Unavailable: 服务配置暂时不可用。"
                    default: messageTYV = "技术问题：\(error.localizedDescription)"
                    }
                    errorTextTYV = messageTYV
                    if let indexTYV = messagesTYV.firstIndex(where: { $0.id == assistantIDTYV }) {
                        messagesTYV[indexTYV].text = messageTYV
                        messagesTYV[indexTYV].status = 2
                    }
                    AnalyticsTYV.logTYV(eventIDTYV: 60308, nameTYV: "ai_chat_response_failure",
                                       paramsTYV: ["model": "deepseek", "stage": askErrorTYV?.stageTYV ?? "response",
                                                   "errReason": error.localizedDescription])
                }
            }
        }
    }

    private func retryAnswerTYV() {
        guard !lastUserTextTYV.isEmpty, !isStreamingTYV else { return }
        AnalyticsTYV.logTYV(eventIDTYV: 60310, nameTYV: "ai_chat_retry_click")
        if let lastAssistantIndexTYV = messagesTYV.lastIndex(where: { $0.sender == 2 }) {
            messagesTYV.remove(at: lastAssistantIndexTYV)
        }
        if let lastUserIndexTYV = messagesTYV.lastIndex(where: { $0.sender == 1 }) {
            let textTYV = messagesTYV[lastUserIndexTYV].text
            messagesTYV.remove(at: lastUserIndexTYV)
            inputTextTYV = textTYV
            sendMessageTYV()
        }
    }

    private func copyAnswerTYV(_ messageTYV: ChatMessageTYV) {
        UIPasteboard.general.string = messageTYV.text
        modelTYV.showToastTYV("Response Copied!")
        AnalyticsTYV.logTYV(eventIDTYV: 60309, nameTYV: "ai_chat_copy_click")
    }

    private func readAloudTYV(_ textTYV: String) {
        let synthesizerTYV = AVSpeechSynthesizer()
        let utteranceTYV = AVSpeechUtterance(string: textTYV)
        utteranceTYV.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        synthesizerTYV.speak(utteranceTYV)
        AnalyticsTYV.logTYV(eventIDTYV: 60311, nameTYV: "ai_chat_read_aloud_click")
    }

    private func shareAnswerTYV(_ textTYV: String) {
        AnalyticsTYV.logTYV(eventIDTYV: 60312, nameTYV: "ai_chat_share_click")
        guard let sceneTYV = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let controllerTYV = sceneTYV.keyWindow?.rootViewController else { return }
        let activityTYV = UIActivityViewController(activityItems: [textTYV], applicationActivities: nil)
        controllerTYV.present(activityTYV, animated: true)
    }

    private func loadConversationTYV(_ conversationTYV: ChatConversationTYV) {
        self.conversationTYV = conversationTYV
        contextTextTYV = contextTextTYV.isEmpty ? "（历史对话）" : contextTextTYV
        Task {
            let loadedTYV = await storeTYV.loadMessagesTYV(conversationIdTYV: conversationTYV.id)
            await MainActor.run {
                messagesTYV = loadedTYV
                stageTYV = 3
            }
        }
    }

    private func saveCurrentConversationTYV(endedTYV: Bool) {
        guard var conversationTYV else { return }
        conversationTYV.updatedDate = Date()
        conversationTYV.isAnswering = false
        let snapshotTYV = conversationTYV
        Task { await storeTYV.saveConversationTYV(snapshotTYV) }
    }
}

// MARK: - 历史列表

struct ChatHistoryTYVView: View {
    let storeTYV: ChatTYVStore
    let onSelectTYV: (ChatConversationTYV) -> Void
    @Environment(\.dismiss) private var dismissTYV
    @State private var conversationsTYV: [ChatConversationTYV] = []
    @State private var isSelectingTYV = false
    @State private var selectedIDsTYV: Set<UUID> = []

    var body: some View {
        NavigationStack {
            List {
                if conversationsTYV.isEmpty {
                    Text("暂无历史会话").foregroundStyle(Color.tyvTextSecondary)
                }
                ForEach(conversationsTYV) { conversationTYV in
                    HStack {
                        if isSelectingTYV {
                            TYVCheckbox(selectedTYV: selectedIDsTYV.contains(conversationTYV.id))
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(displayTitleTYV(conversationTYV.conversationType))
                                .font(.system(size: 15, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                            Text(conversationTYV.lastMessage.isEmpty ? "尚无消息" : conversationTYV.lastMessage)
                                .font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary).lineLimit(1)
                            Text(conversationTYV.createdDate.formatted(date: .abbreviated, time: .shortened))
                                .font(.system(size: 9)).foregroundStyle(Color.tyvArrow)
                        }
                        Spacer()
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if isSelectingTYV {
                            if selectedIDsTYV.contains(conversationTYV.id) { selectedIDsTYV.remove(conversationTYV.id) } else { selectedIDsTYV.insert(conversationTYV.id) }
                        } else {
                            onSelectTYV(conversationTYV)
                        }
                    }
                }
            }
            .navigationTitle(isSelectingTYV ? "Selected" : "Select")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if isSelectingTYV {
                        Button("删除", role: .destructive) {
                            let idsTYV = selectedIDsTYV
                            Task {
                                await storeTYV.deleteConversationsTYV(idsTYV)
                                await reloadTYV()
                            }
                            selectedIDsTYV = []
                            isSelectingTYV = false
                        }
                    } else {
                        Button("关闭") { dismissTYV() }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(isSelectingTYV ? "完成" : "选择") {
                        isSelectingTYV.toggle()
                        selectedIDsTYV = []
                    }
                }
            }
        }
        .task { await reloadTYV() }
    }

    private func reloadTYV() async {
        conversationsTYV = await storeTYV.loadConversationsTYV()
    }

    private func displayTitleTYV(_ typeTYV: String) -> String {
        if let toolTYV = AskAIToolTYV(rawValue: typeTYV) {
            return toolTYV.historyTitleTYV
        }
        return "Ask AI"
    }
}
