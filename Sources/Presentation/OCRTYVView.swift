// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import UIKit

struct OCRTYVView: View {
    let documentIDTYV: UUID
    let pageIndexTYV: Int
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @State private var phaseTYV = 0 // 0 语言选择, 1 识别中, 2 结果
    @State private var selectedLanguageTYV = PreferencesTYV.ocrLanguageTYV
    @State private var recognizedTextTYV = ""
    @State private var resultImageTYV: UIImage?
    @State private var showsImageTYV = false
    @State private var errorMessageTYV: String?
    @State private var showErrorTYV = false
    @State private var showShareTYV = false
    @State private var shareItemsTYV: [Any] = []
    @State private var asHTMLTYV = PreferencesTYV.ocrResultAsHTMLTYV

    private var documentTYV: RecordTYVDocument? { modelTYV.documentTYV(idTYV: documentIDTYV) }
    private var pageTYV: RecordTYVPage? {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { return nil }
        return documentTYV.pages[pageIndexTYV]
    }

    var body: some View {
        NavigationStack {
            Group {
                if phaseTYV == 0 {
                    languageSelectionTYV
                } else if phaseTYV == 1 {
                    recognitionProgressTYV
                } else {
                    resultViewTYV
                }
            }
            .navigationTitle(phaseTYV == 0 ? "选择识别语言" : "识别结果")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") {
                        if phaseTYV == 2 { phaseTYV = 0 } else { onCloseTYV() }
                    }
                }
                if phaseTYV == 2 {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("完成") { finishTYV() }
                    }
                }
            }
        }
        .sheet(isPresented: $showShareTYV) { ShareSheetTYV(itemsTYV: shareItemsTYV) }
        .alert(errorMessageTYV ?? "提示", isPresented: $showErrorTYV) {
            Button("好", role: .cancel) {}
        } message: {
            Text(errorMessageTYV ?? "")
        }
    }

    private var languageSelectionTYV: some View {
        List {
            Section {
                Text("请选择要识别的文字语言")
                    .font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                ForEach(CatalogTYV.languagesTYV) { languageTYV in
                    Button {
                        selectedLanguageTYV = languageTYV.langTYV
                        PreferencesTYV.ocrLanguageTYV = languageTYV.langTYV
                        startRecognitionTYV()
                    } label: {
                        HStack {
                            Text(languageTYV.nameTYV).foregroundStyle(Color.tyvTextPrimary)
                            Spacer()
                            if selectedLanguageTYV == languageTYV.langTYV {
                                Image(systemName: "checkmark").foregroundStyle(Color.tyvPrimary)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            } footer: {
                Text("识别在设备本地完成，不上传你的文档图像。")
            }
        }
        .overlay(alignment: .bottom) {
            Button("开始识别") { startRecognitionTYV() }
                .buttonStyle(TYVPrimaryButtonStyle())
                .padding(16)
        }
    }

    private var recognitionProgressTYV: some View {
        VStack(spacing: 18) {
            ProgressView().scaleEffect(1.4).tint(Color.tyvPrimary)
            Text("正在识别文字...").font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
            Text("请稍候").font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.tyvPageBackground)
    }

    private var resultViewTYV: some View {
        VStack(spacing: 0) {
            HStack {
                Picker("", selection: $showsImageTYV) {
                    Text("文本").tag(false)
                    Text("原图").tag(true)
                }
                .pickerStyle(.segmented)
                .frame(width: 140)
                Spacer()
                Toggle("HTML", isOn: $asHTMLTYV)
                    .toggleStyle(.switch)
                    .font(.system(size: 11))
                    .tint(Color.tyvPrimary)
                    .onChange(of: asHTMLTYV) { newValueTYV in
                        PreferencesTYV.ocrResultAsHTMLTYV = newValueTYV
                    }
            }
            .padding(.horizontal, 14).padding(.vertical, 8)
            if showsImageTYV {
                if let resultImageTYV {
                    Image(uiImage: resultImageTYV).resizable().aspectRatio(contentMode: .fit).padding(12)
                } else {
                    Text("原图不可用").foregroundStyle(Color.tyvTextSecondary)
                }
                Spacer()
            } else {
                if recognizedTextTYV.isEmpty {
                    VStack(spacing: 12) {
                        Spacer()
                        Image(systemName: "text.badge.xmark").font(.system(size: 40)).foregroundStyle(Color.tyvArrow)
                        Text("未识别到文字").font(.system(size: 15, weight: .semibold))
                        Spacer()
                    }
                } else {
                    TextEditor(text: $recognizedTextTYV)
                        .font(.system(size: 14))
                        .padding(12)
                        .scrollContentBackground(.hidden)
                        .background(Color.tyvPageBackground)
                }
            }
            bottomBarTYV
        }
        .background(Color.tyvPageBackground)
    }

    private var bottomBarTYV: some View {
        HStack(spacing: 8) {
            resultActionTYV("doc.badge.plus", "转 Word") { exportWordTYV() }
            resultActionTYV("doc.richtext", "转 PDF") { exportPDFTYV() }
            resultActionTYV("doc.on.doc", "复制") { copyTYV() }
            resultActionTYV("square.and.arrow.up", "分享") { shareTYV() }
            resultActionTYV("checkmark", "完成") { finishTYV() }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(Color.tyvPageBackground)
        .overlay(alignment: .top) { Rectangle().fill(Color.tyvSeparator).frame(height: 0.5) }
    }

    private func resultActionTYV(_ iconTYV: String, _ titleTYV: String, actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            VStack(spacing: 3) {
                Image(systemName: iconTYV).font(.system(size: 16))
                Text(titleTYV).font(.system(size: 9))
            }
            .foregroundStyle(Color.tyvTextPrimary)
            .frame(maxWidth: .infinity).frame(height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func startRecognitionTYV() {
        guard let pageTYV, let imageTYV = ImageTYVRenderer.renderPageTYV(pageTYV: pageTYV) else {
            errorMessageTYV = "图像不可用，请重新拍摄"
            showErrorTYV = true
            return
        }
        resultImageTYV = imageTYV
        phaseTYV = 1
        Task {
            do {
                let textTYV = try await ImageTYVRenderer.recognizedTextTYV(inTYV: imageTYV, languageTYV: selectedLanguageTYV)
                recognizedTextTYV = textTYV
                phaseTYV = 2
                PreferencesTYV.ocrUsedCountTYV += 1
                if textTYV.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    errorMessageTYV = "未识别到文字"
                    showErrorTYV = true
                } else {
                    saveRecognizedTYV(textTYV)
                }
            } catch {
                phaseTYV = 2
                errorMessageTYV = "文字识别失败"
                showErrorTYV = true
            }
        }
    }

    private func saveRecognizedTYV(_ textTYV: String) {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { return }
        var pagesTYV = documentTYV.pages
        pagesTYV[pageIndexTYV].recognizedText = textTYV
        var updatedDocTYV = documentTYV
        updatedDocTYV.content = pagesTYV.map(\.recognizedText).joined(separator: "\n")
        Task {
            _ = await modelTYV.updatePagesTYV(documentIDTYV: documentTYV.id, pagesTYV: pagesTYV)
            _ = await modelTYV.updateDocumentTYV(updatedDocTYV)
        }
    }

    private func copyTYV() {
        guard !recognizedTextTYV.isEmpty else {
            errorMessageTYV = "未识别到文字"
            showErrorTYV = true
            return
        }
        UIPasteboard.general.string = recognizedTextTYV
        modelTYV.showToastTYV("已复制到剪贴板")
    }

    private func shareTYV() {
        if !recognizedTextTYV.isEmpty {
            shareItemsTYV = [recognizedTextTYV]
        } else if let pdfTYV = makeTextPDFTYV() {
            shareItemsTYV = [pdfTYV]
        }
        showShareTYV = true
    }

    private func exportWordTYV() {
        guard !recognizedTextTYV.isEmpty else { return }
        do {
            let urlTYV = try DocxTYVWriter.writeTYV(textTYV: recognizedTextTYV, fileNameTYV: "OCR_\(Int(Date().timeIntervalSince1970)).docx")
            shareItemsTYV = [urlTYV]
            showShareTYV = true
        } catch {
            errorMessageTYV = "导出 Word 失败：\(error.localizedDescription)"
            showErrorTYV = true
        }
    }

    private func exportPDFTYV() {
        guard let urlTYV = makeTextPDFTYV() else { return }
        shareItemsTYV = [urlTYV]
        showShareTYV = true
    }

    private func makeTextPDFTYV() -> URL? {
        let pageSizeTYV = CGSize(width: 595, height: 842)
        let formatTYV = UIGraphicsPDFRendererFormat()
        formatTYV.documentInfo = [kCGPDFContextTitle as String: "OCR 识别结果"]
        let rendererTYV = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: pageSizeTYV), format: formatTYV)
        let dataTYV = rendererTYV.pdfData { contextTYV in
            contextTYV.beginPage()
            let marginTYV: CGFloat = 40
            let attributesTYV: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.black
            ]
            let textTYV = recognizedTextTYV.isEmpty ? "未识别到文字" : recognizedTextTYV
            (textTYV as NSString).draw(in: CGRect(x: marginTYV, y: marginTYV, width: pageSizeTYV.width - marginTYV * 2,
                                                   height: pageSizeTYV.height - marginTYV * 2), withAttributes: attributesTYV)
        }
        let urlTYV = TYVLocations.exportDirectoryURL.appendingPathComponent("OCR_\(Int(Date().timeIntervalSince1970)).pdf")
        do {
            try dataTYV.write(to: urlTYV, options: .atomic)
            return urlTYV
        } catch {
            return nil
        }
    }

    private func finishTYV() {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { onCloseTYV(); return }
        var pagesTYV = documentTYV.pages
        if !recognizedTextTYV.isEmpty {
            pagesTYV[pageIndexTYV].recognizedText = recognizedTextTYV
        }
        Task {
            _ = await modelTYV.updatePagesTYV(documentIDTYV: documentIDTYV, pagesTYV: pagesTYV)
            onCloseTYV()
        }
    }
}

// MARK: - Word 导出（最小 DOCX 写入器）

enum DocxTYVWriter {
    static func writeTYV(textTYV: String, fileNameTYV: String) throws -> URL {
        let paragraphsTYV = textTYV.components(separatedBy: .newlines)
        var bodyTYV = ""
        for paragraphTYV in paragraphsTYV {
            let escapedTYV = escapeTYV(paragraphTYV)
            bodyTYV += "<w:p><w:r><w:t xml:space=\"preserve\">\(escapedTYV)</w:t></w:r></w:p>"
        }
        let documentXMLTYV = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>\(bodyTYV)<w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440"/></w:sectPr></w:body></w:document>
        """
        let contentTypesTYV = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>
        """
        let relsTYV = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>
        """
        var zipTYV = ZipTYVWriter()
        zipTYV.addFileTYV(nameTYV: "[Content_Types].xml", contentTYV: contentTypesTYV)
        zipTYV.addFileTYV(nameTYV: "_rels/.rels", contentTYV: relsTYV)
        zipTYV.addFileTYV(nameTYV: "word/document.xml", contentTYV: documentXMLTYV)
        let dataTYV = zipTYV.finalizeTYV()
        let urlTYV = TYVLocations.exportDirectoryURL.appendingPathComponent(fileNameTYV)
        try dataTYV.write(to: urlTYV, options: .atomic)
        return urlTYV
    }

    private static func escapeTYV(_ valueTYV: String) -> String {
        valueTYV
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }
}

struct ZipTYVWriter {
    private struct EntryTYV {
        let nameTYV: String
        let crcTYV: UInt32
        let sizeTYV: UInt32
        let offsetTYV: UInt32
    }

    private var dataTYV = Data()
    private var entriesTYV: [EntryTYV] = []

    mutating func addFileTYV(nameTYV: String, contentTYV: String) {
        let contentDataTYV = Data(contentTYV.utf8)
        let crcTYV = ZipTYVWriter.crc32TYV(contentDataTYV)
        let offsetTYV = UInt32(dataTYV.count)
        let nameDataTYV = Data(nameTYV.utf8)
        dataTYV.append(le32TYV(0x04034b50))
        dataTYV.append(le16TYV(20))
        dataTYV.append(le16TYV(0x0800))
        dataTYV.append(le16TYV(0))
        dataTYV.append(le16TYV(0))
        dataTYV.append(le16TYV(0))
        dataTYV.append(le32TYV(crcTYV))
        dataTYV.append(le32TYV(UInt32(contentDataTYV.count)))
        dataTYV.append(le32TYV(UInt32(contentDataTYV.count)))
        dataTYV.append(le16TYV(UInt16(nameDataTYV.count)))
        dataTYV.append(le16TYV(0))
        dataTYV.append(nameDataTYV)
        dataTYV.append(contentDataTYV)
        entriesTYV.append(EntryTYV(nameTYV: nameTYV, crcTYV: crcTYV, sizeTYV: UInt32(contentDataTYV.count), offsetTYV: offsetTYV))
    }

    mutating func finalizeTYV() -> Data {
        let centralStartTYV = UInt32(dataTYV.count)
        for entryTYV in entriesTYV {
            let nameDataTYV = Data(entryTYV.nameTYV.utf8)
            dataTYV.append(le32TYV(0x02014b50))
            dataTYV.append(le16TYV(20))
            dataTYV.append(le16TYV(20))
            dataTYV.append(le16TYV(0x0800))
            dataTYV.append(le16TYV(0))
            dataTYV.append(le16TYV(0))
            dataTYV.append(le16TYV(0))
            dataTYV.append(le32TYV(entryTYV.crcTYV))
            dataTYV.append(le32TYV(entryTYV.sizeTYV))
            dataTYV.append(le32TYV(entryTYV.sizeTYV))
            dataTYV.append(le16TYV(UInt16(nameDataTYV.count)))
            dataTYV.append(le16TYV(0))
            dataTYV.append(le16TYV(0))
            dataTYV.append(le16TYV(0))
            dataTYV.append(le16TYV(0))
            dataTYV.append(le32TYV(0))
            dataTYV.append(le32TYV(entryTYV.offsetTYV))
            dataTYV.append(nameDataTYV)
        }
        let centralSizeTYV = UInt32(dataTYV.count) - centralStartTYV
        dataTYV.append(le32TYV(0x06054b50))
        dataTYV.append(le16TYV(0))
        dataTYV.append(le16TYV(0))
        dataTYV.append(le16TYV(UInt16(entriesTYV.count)))
        dataTYV.append(le16TYV(UInt16(entriesTYV.count)))
        dataTYV.append(le32TYV(centralSizeTYV))
        dataTYV.append(le32TYV(centralStartTYV))
        dataTYV.append(le16TYV(0))
        return dataTYV
    }

    private func le16TYV(_ valueTYV: UInt16) -> Data {
        var littleTYV = valueTYV.littleEndian
        return Data(bytes: &littleTYV, count: 2)
    }

    private func le32TYV(_ valueTYV: UInt32) -> Data {
        var littleTYV = valueTYV.littleEndian
        return Data(bytes: &littleTYV, count: 4)
    }

    static func crc32TYV(_ dataTYV: Data) -> UInt32 {
        var crcTYV: UInt32 = 0xFFFFFFFF
        for byteTYV in dataTYV {
            crcTYV ^= UInt32(byteTYV)
            for _ in 0..<8 {
                if crcTYV & 1 == 1 {
                    crcTYV = (crcTYV >> 1) ^ 0xEDB88320
                } else {
                    crcTYV >>= 1
                }
            }
        }
        return crcTYV ^ 0xFFFFFFFF
    }
}
