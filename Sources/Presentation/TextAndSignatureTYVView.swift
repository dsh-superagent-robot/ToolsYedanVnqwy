// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import UIKit

// MARK: - 文字图层

struct TextOverlayTYVView: View {
    let documentIDTYV: UUID
    let pageIndexTYV: Int
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions

    @State private var textTYV = ""
    @State private var selectedFontTYV = CatalogTYV.fontsTYV.first?.filenameTYV ?? "PingFangSC-Regular"
    @State private var fontSizeTYV = 28.0
    @State private var colorHexTYV = "#000000"
    @State private var opacityTYV = 100.0
    @State private var boldTYV = false
    @State private var italicTYV = false
    @State private var underlineTYV = false
    @State private var alignmentTYV = 0
    @State private var baseImageTYV: UIImage?
    @State private var showFontPickerTYV = false
    @State private var showColorPickerTYV = false
    @State private var errorMessageTYV: String?
    @State private var showAddConfirmationTYV = false

    private var documentTYV: RecordTYVDocument? { modelTYV.documentTYV(idTYV: documentIDTYV) }
    private var pageTYV: RecordTYVPage? {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { return nil }
        return documentTYV.pages[pageIndexTYV]
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                headerAreaTYV
                GeometryReader { geometryTYV in
                    ZStack {
                        if let baseImageTYV {
                            Image(uiImage: baseImageTYV)
                                .resizable().aspectRatio(contentMode: .fit)
                                .frame(width: geometryTYV.size.width, height: geometryTYV.size.height)
                                .blur(radius: 1.2)
                                .overlay(Color.black.opacity(0.25))
                            VStack {
                                Spacer()
                                textPreviewTYV(widthTYV: geometryTYV.size.width)
                                Spacer()
                            }
                        } else {
                            ProgressView().tint(.white)
                        }
                    }
                }
                editorAreaTYV
            }
        }
        .onAppear(perform: loadBaseTYV)
        .sheet(isPresented: $showFontPickerTYV) {
            fontPickerTYV
        }
        .sheet(isPresented: $showColorPickerTYV) {
            colorPickerTYV
        }
        .alert("提示", isPresented: Binding(get: { errorMessageTYV != nil }, set: { if !$0 { errorMessageTYV = nil } })) {
            Button("好", role: .cancel) { errorMessageTYV = nil }
        } message: {
            Text(errorMessageTYV ?? "")
        }
        .tyvPaywallCover()
    }

    private var headerAreaTYV: some View {
        HStack {
            Button { onCloseTYV() } label: {
                Image(systemName: "xmark").foregroundStyle(.white).font(.system(size: 16, weight: .semibold))
                    .frame(width: 38, height: 38).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Spacer()
            Text("文字与水印").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
            Spacer()
            Button { applyTYV() } label: {
                Text("应用").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14).padding(.vertical, 8)
    }

    private func textPreviewTYV(widthTYV: CGFloat) -> some View {
        Text(textTYV.isEmpty ? "输入文字后预览" : textTYV)
            .font(fontForPreviewTYV(sizeTYV: fontSizeTYV * (widthTYV / 595.0) * 1.5))
            .foregroundStyle(contentColorTYV.opacity(opacityTYV / 100.0))
            .underline(underlineTYV)
            .multilineTextAlignment(alignmentForTYV)
            .padding(8)
            .frame(maxWidth: widthTYV * 0.86, alignment: alignmentFrameTYV)
    }

    private func fontForPreviewTYV(sizeTYV: CGFloat) -> Font {
        var fontTYV = Font.custom(selectedFontTYV, size: sizeTYV)
        if boldTYV { fontTYV = fontTYV.bold() }
        if italicTYV { fontTYV = fontTYV.italic() }
        return fontTYV
    }

    private var contentColorTYV: Color { Color(uiColor: UIColor.tyvHex(colorHexTYV)) }
    private var alignmentForTYV: TextAlignment {
        [.leading, .center, .trailing][min(max(alignmentTYV, 0), 2)]
    }
    private var alignmentFrameTYV: Alignment {
        [.leading, .center, .trailing][min(max(alignmentTYV, 0), 2)]
    }

    private var editorAreaTYV: some View {
        VStack(spacing: 10) {
            TextEditor(text: $textTYV)
                .font(.system(size: 14))
                .foregroundStyle(Color.tyvTextPrimary)
                .scrollContentBackground(.hidden)
                .padding(8)
                .frame(height: 78)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.tyvCellBackground))
                .overlay(
                    Group {
                        if textTYV.isEmpty {
                            Text("输入文字内容").font(.system(size: 14)).foregroundStyle(Color.tyvTextSecondary)
                                .padding(.leading, 14).padding(.top, 16).allowsHitTesting(false)
                        }
                    }, alignment: .topLeading
                )
                .padding(.horizontal, 14)

            HStack(spacing: 4) {
                styleButtonTYV(iconTYV: "textformat", titleTYV: "字体") { showFontPickerTYV = true }
                styleButtonTYV(iconTYV: "paintpalette", titleTYV: "颜色") { showColorPickerTYV = true }
                styleButtonTYV(iconTYV: "textformat.size", titleTYV: "字号") { showSizeSheetTYV = true }
                styleButtonTYV(iconTYV: "circle.lefthalf.filled", titleTYV: "透明度") { showOpacitySheetTYV = true }
                styleButtonTYV(iconTYV: "underline", titleTYV: "下划线", activeTYV: underlineTYV) { underlineTYV.toggle() }
                styleButtonTYV(iconTYV: "bold", titleTYV: "加粗", activeTYV: boldTYV) { boldTYV.toggle() }
                styleButtonTYV(iconTYV: "italic", titleTYV: "斜体", activeTYV: italicTYV) { italicTYV.toggle() }
                styleButtonTYV(iconTYV: "text.alignleft", titleTYV: "对齐") { alignmentTYV = (alignmentTYV + 1) % 3 }
            }
            .padding(.horizontal, 10)

            Button("添加到页面") { applyTYV() }
                .buttonStyle(TYVPrimaryButtonStyle())
                .padding(.horizontal, 14)
                .padding(.bottom, 10)
        }
        .padding(.top, 8)
        .background(Color.tyvPageBackground)
        .sheet(isPresented: $showSizeSheetTYV) {
            VStack(spacing: 16) {
                Text("字号 \(Int(fontSizeTYV))").font(.system(size: 16, weight: .semibold))
                Slider(value: $fontSizeTYV, in: 8...120, step: 1).tint(Color.tyvPrimary).padding(.horizontal, 24)
                Button("完成") { showSizeSheetTYV = false }.buttonStyle(TYVPrimaryButtonStyle()).padding(.horizontal, 40)
            }
            .padding(20)
            .presentationDetents([.height(200)])
        }
        .sheet(isPresented: $showOpacitySheetTYV) {
            VStack(spacing: 16) {
                Text("透明度 \(Int(opacityTYV))%").font(.system(size: 16, weight: .semibold))
                Slider(value: $opacityTYV, in: 0...100, step: 1).tint(Color.tyvPrimary).padding(.horizontal, 24)
                Button("完成") { showOpacitySheetTYV = false }.buttonStyle(TYVPrimaryButtonStyle()).padding(.horizontal, 40)
            }
            .padding(20)
            .presentationDetents([.height(200)])
        }
    }

    @State private var showSizeSheetTYV = false
    @State private var showOpacitySheetTYV = false

    private func styleButtonTYV(iconTYV: String, titleTYV: String, activeTYV: Bool = false, actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            VStack(spacing: 3) {
                Image(systemName: iconTYV).font(.system(size: 15))
                Text(titleTYV).font(.system(size: 8))
            }
            .foregroundStyle(activeTYV ? Color.tyvPrimary : Color.tyvTextSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: 42)
            .background(RoundedRectangle(cornerRadius: 8).fill(activeTYV ? Color.tyvPrimary.opacity(0.1) : Color.clear))
        }
        .buttonStyle(.plain)
    }

    private var fontPickerTYV: some View {
        NavigationStack {
            List {
                ForEach(CatalogTYV.fontsTYV) { fontTYV in
                    Button {
                        if fontTYV.isPremiumTYV && !subscriptionTYV.isPremiumTYV {
                            actionsTYV.requirePremiumTYV(sourceTYV: "font") {
                                selectedFontTYV = fontTYV.filenameTYV
                            }
                        } else {
                            selectedFontTYV = fontTYV.filenameTYV
                        }
                        showFontPickerTYV = false
                    } label: {
                        HStack {
                            Text(fontTYV.nameTYV)
                                .font(.custom(fontTYV.filenameTYV, size: 17))
                                .foregroundStyle(Color.tyvTextPrimary)
                            Spacer()
                            if fontTYV.isPremiumTYV && !subscriptionTYV.isPremiumTYV {
                                Image(systemName: "crown.fill").font(.system(size: 11)).foregroundStyle(Color.tyvPrimary)
                            }
                            if selectedFontTYV == fontTYV.filenameTYV {
                                Image(systemName: "checkmark").foregroundStyle(Color.tyvPrimary)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("字体")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭") { showFontPickerTYV = false } } }
        }
        .presentationDetents([.medium, .large])
    }

    @State private var wheelColorTYV = Color.red

    private var colorPickerTYV: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    ColorPicker("色轮", selection: $wheelColorTYV, supportsOpacity: false)
                        .font(.system(size: 14))
                    Button("使用该颜色") {
                        colorHexTYV = hexTYV(fromTYV: wheelColorTYV)
                        showColorPickerTYV = false
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.tyvPrimary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 5), spacing: 16) {
                ForEach(CatalogTYV.colorsTYV.filter { $0 != "color_wheel" }, id: \.self) { hexTYV in
                    Button {
                        colorHexTYV = hexTYV
                        showColorPickerTYV = false
                    } label: {
                        Circle()
                            .fill(Color(uiColor: UIColor.tyvHex(hexTYV)))
                            .frame(width: 46, height: 46)
                            .overlay(Circle().stroke(colorHexTYV == hexTYV ? Color.tyvPrimary : Color.tyvBorder, lineWidth: colorHexTYV == hexTYV ? 3 : 1))
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
            }
            .navigationTitle("颜色")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭") { showColorPickerTYV = false } } }
        }
        .presentationDetents([.height(320)])
    }

    private func hexTYV(fromTYV colorTYV: Color) -> String {
        let uiColorTYV = UIColor(colorTYV)
        var redTYV: CGFloat = 0, greenTYV: CGFloat = 0, blueTYV: CGFloat = 0, alphaTYV: CGFloat = 0
        uiColorTYV.getRed(&redTYV, green: &greenTYV, blue: &blueTYV, alpha: &alphaTYV)
        return String(format: "#%02X%02X%02X", Int(redTYV * 255), Int(greenTYV * 255), Int(blueTYV * 255))
    }

    private func loadBaseTYV() {
        guard let pageTYV else { return }
        Task {
            let imageTYV = await Task.detached(priority: .userInitiated) { () -> UIImage? in
                guard let sourceTYV = ImageTYVRenderer.imageTYV(forTYVPage: pageTYV) else { return nil }
                let rotatedTYV = ImageTYVRenderer.rotatedImageTYV(sourceTYV, degreesTYV: pageTYV.rotation)
                let croppedTYV = ImageTYVRenderer.croppedImageTYV(rotatedTYV, quadTYV: pageTYV.cropPoints)
                let filteredTYV = ImageTYVRenderer.filteredImageTYV(croppedTYV, filterIDTYV: pageTYV.filterID, brightnessTYV: pageTYV.brightness, contrastTYV: pageTYV.contrast)
                let erasedTYV = ImageTYVRenderer.applyingEraserTYV(filteredTYV, strokesTYV: pageTYV.eraseStrokes)
                return ImageTYVRenderer.downsampledTYV(erasedTYV, maxPixelTYV: 1400)
            }.value
            baseImageTYV = imageTYV
        }
    }

    private func applyTYV() {
        let trimmedTYV = textTYV.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTYV.isEmpty else { errorMessageTYV = "请输入文字内容"; return }
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { return }
        if let fontTYV = CatalogTYV.fontsTYV.first(where: { $0.filenameTYV == selectedFontTYV }), fontTYV.isPremiumTYV, !subscriptionTYV.isPremiumTYV {
            actionsTYV.requirePremiumTYV(sourceTYV: "font") { applyTYV() }
            return
        }
        var pagesTYV = documentTYV.pages
        let overlayTYV = RecordTYVOverlay(
            kind: .text,
            text: trimmedTYV,
            fontFamily: selectedFontTYV,
            fontSize: fontSizeTYV,
            colorHex: colorHexTYV,
            opacity: opacityTYV / 100.0,
            bold: boldTYV,
            italic: italicTYV,
            underline: underlineTYV,
            alignment: alignmentTYV,
            frame: RecordTYVRect(x: 0.1, y: 0.4, width: 0.8, height: 0.2)
        )
        pagesTYV[pageIndexTYV].overlays.append(overlayTYV)
        Task {
            _ = await modelTYV.updatePagesTYV(documentIDTYV: documentIDTYV, pagesTYV: pagesTYV)
            onCloseTYV()
        }
    }
}

// MARK: - 签名

struct SignatureTYVView: View {
    let documentIDTYV: UUID
    let pageIndexTYV: Int
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions

    @State private var tabTYV = 0
    @State private var pathPointsTYV: [[CGPoint]] = []
    @State private var currentStrokeTYV: [CGPoint] = []
    @State private var textTYV = ""
    @State private var fontNameTYV = "PingFangSC-Regular"
    @State private var fontSizeTYV = 34.0
    @State private var colorHexTYV = "#000000"
    @State private var selectedDateTYV = Date()
    @State private var includeTimeTYV = false
    @State private var dateFormatTYV = 0
    @State private var dateStyleTYV = 0
    @State private var checkStyleTYV = 0
    @State private var showImagePickerTYV = false
    @State private var showTextSheetTYV = false
    @State private var showDateSheetTYV = false
    @State private var errorMessageTYV: String?

    private var documentTYV: RecordTYVDocument? { modelTYV.documentTYV(idTYV: documentIDTYV) }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            SecureShieldTYV()
            VStack(spacing: 0) {
                headerTYV
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(["手写", "绘图", "图片", "文字", "日期", "复选"], id: \.self) { titleTYV in
                            Button {
                                tabTYV = ["手写", "绘图", "图片", "文字", "日期", "复选"].firstIndex(of: titleTYV) ?? 0
                                handleTabTYV(tabTYV)
                            } label: {
                                Text(titleTYV)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(tabTYV == (["手写", "绘图", "图片", "文字", "日期", "复选"].firstIndex(of: titleTYV) ?? 0) ? .black : .white.opacity(0.7))
                                    .padding(.horizontal, 14).padding(.vertical, 7)
                                    .background(Capsule().fill(tabTYV == (["手写", "绘图", "图片", "文字", "日期", "复选"].firstIndex(of: titleTYV) ?? 0) ? Color.tyvPrimary : Color.white.opacity(0.12)))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 14).padding(.vertical, 8)
                }
                canvasTYV
                Text(tabTYV == 0 || tabTYV == 1 ? "用手指在下方画布上签名" : "点击下方按钮完成签名")
                    .font(.system(size: 11)).foregroundStyle(.white.opacity(0.6)).padding(.bottom, 8)
            }
        }
        .onAppear {
            if subscriptionTYV.isPremiumTYV {
                // 已订阅不再展示升级横幅
            }
        }
        .sheet(isPresented: $showImagePickerTYV) {
            PhotoLibraryPickerTYV(maxSelectionTYV: 1) { imagesTYV in
                showImagePickerTYV = false
                if let imageTYV = imagesTYV.first { insertSignatureImageTYV(imageTYV, kindTYV: .imageSignature) }
            } onCancelTYV: { showImagePickerTYV = false }
        }
        .sheet(isPresented: $showTextSheetTYV) {
            textSignatureSheetTYV
        }
        .sheet(isPresented: $showDateSheetTYV) {
            dateSignatureSheetTYV
        }
         .alert("错误", isPresented: Binding(get: { errorMessageTYV != nil }, set: { if !$0 { errorMessageTYV = nil } })) {
            Button("好", role: .cancel) { errorMessageTYV = nil }
        } message: {
            Text("图片保存失败，请联系：\(errorMessageTYV ?? "")")
        }
        .tyvPaywallCover()
    }

    private var headerTYV: some View {
        VStack(spacing: 8) {
            HStack {
                Button { onCloseTYV() } label: {
                    Image(systemName: "xmark").foregroundStyle(.white).font(.system(size: 16, weight: .semibold))
                        .frame(width: 38, height: 38).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Spacer()
                Text("电子签名").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                Spacer()
                Button { saveSignatureTYV() } label: {
                    Text("保存").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14).padding(.top, 8)
            if !subscriptionTYV.isPremiumTYV {
                HStack(spacing: 8) {
                    Image(systemName: "crown.fill").font(.system(size: 11)).foregroundStyle(Color.tyvPrimary)
                    Text("升级高级版即可使用并保存全部功能")
                        .font(.system(size: 10)).foregroundStyle(.white.opacity(0.8)).lineLimit(2)
                    Spacer()
                    Button("升级") { actionsTYV.openPaywallTYV(sourceTYV: "signature") }
                        .font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.08)))
                .padding(.horizontal, 14)
            }
        }
    }

    private var canvasTYV: some View {
        GeometryReader { geometryTYV in
            ZStack {
                Color.white
                if tabTYV == 0 || tabTYV == 1 {
                    Canvas { contextTYV, sizeTYV in
                        for strokeTYV in pathPointsTYV {
                            var pathTYV = Path()
                            guard let firstTYV = strokeTYV.first else { continue }
                            pathTYV.move(to: firstTYV)
                            for pointTYV in strokeTYV.dropFirst() { pathTYV.addLine(to: pointTYV) }
                            contextTYV.stroke(pathTYV, with: .color(.black), style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                        }
                        if !currentStrokeTYV.isEmpty {
                            var pathTYV = Path()
                            pathTYV.move(to: currentStrokeTYV[0])
                            for pointTYV in currentStrokeTYV.dropFirst() { pathTYV.addLine(to: pointTYV) }
                            contextTYV.stroke(pathTYV, with: .color(.black), style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                        }
                    }
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { valueTYV in
                                currentStrokeTYV.append(valueTYV.location)
                            }
                            .onEnded { _ in
                                if !currentStrokeTYV.isEmpty {
                                    pathPointsTYV.append(currentStrokeTYV)
                                    currentStrokeTYV = []
                                }
                            }
                    )
                    VStack {
                        Spacer()
                        HStack {
                            Button("清空") { pathPointsTYV = [] }
                                .font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                            Spacer()
                            Button("完成手写") { commitDrawingTYV() }
                                .font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
                        }
                        .padding(12)
                    }
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: tabIconTYV).font(.system(size: 44, weight: .light)).foregroundStyle(Color.tyvPrimary)
                        Text(tabHintTYV).font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
                        Button(tabActionTitleTYV) { handleTabTYV(tabTYV) }
                            .buttonStyle(TYVPrimaryButtonStyle(filledTYV: false))
                            .padding(.horizontal, 50)
                        if tabTYV == 5 {
                            HStack(spacing: 10) {
                                ForEach(0..<3, id: \.self) { styleTYV in
                                    Button {
                                        checkStyleTYV = styleTYV
                                    } label: {
                                        Text(["✓", "•", "-"][styleTYV])
                                            .font(.system(size: 24, weight: .bold))
                                            .frame(width: 46, height: 46)
                                            .foregroundStyle(checkStyleTYV == styleTYV ? .white : Color.tyvTextPrimary)
                                            .background(RoundedRectangle(cornerRadius: 10).fill(checkStyleTYV == styleTYV ? Color.tyvPrimary : Color.tyvCellBackground))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 8)
    }

    private var tabIconTYV: String {
        switch tabTYV {
        case 2: "photo"
        case 3: "textformat"
        case 4: "calendar"
        default: "checkmark.square"
        }
    }
    private var tabHintTYV: String {
        switch tabTYV {
        case 2: "从相册选择一张图片作为签名"
        case 3: "输入姓名或签名的文字"
        case 4: "选择日期与格式插入签名"
        default: "选择复选框形态"
        }
    }
    private var tabActionTitleTYV: String {
        switch tabTYV {
        case 2: "选择图片"
        case 3: "输入文字"
        case 4: "选择日期"
        default: "插入复选框"
        }
    }

    private func handleTabTYV(_ tabTYV: Int) {
        switch tabTYV {
        case 2: showImagePickerTYV = true
        case 3: showTextSheetTYV = true
        case 4: showDateSheetTYV = true
        case 5: insertCheckTYV()
        default: break
        }
    }

    private func commitDrawingTYV() {
        guard !pathPointsTYV.isEmpty else { return }
        let sizeTYV = CGSize(width: 600, height: 220)
        let formatTYV = UIGraphicsImageRendererFormat()
        formatTYV.scale = 1
        formatTYV.opaque = false
        let imageTYV = UIGraphicsImageRenderer(size: sizeTYV, format: formatTYV).image { _ in
            UIColor.white.setFill()
            UIBezierPath(rect: CGRect(origin: .zero, size: sizeTYV)).fill()
            UIColor.black.setStroke()
            for strokeTYV in pathPointsTYV {
                guard let firstTYV = strokeTYV.first else { continue }
                let pathTYV = UIBezierPath()
                pathTYV.lineWidth = 3.2
                pathTYV.lineCapStyle = .round
                pathTYV.lineJoinStyle = .round
                pathTYV.move(to: scaledPointTYV(firstTYV, sizeTYV: sizeTYV))
                for pointTYV in strokeTYV.dropFirst() {
                    pathTYV.addLine(to: scaledPointTYV(pointTYV, sizeTYV: sizeTYV))
                }
                pathTYV.stroke()
            }
        }
        insertSignatureImageTYV(imageTYV, kindTYV: .signature)
    }

    private func scaledPointTYV(_ pointTYV: CGPoint, sizeTYV: CGSize) -> CGPoint {
        // 画布坐标近似映射到导出画布，保持笔迹比例。
        CGPoint(x: pointTYV.x * 1.6, y: pointTYV.y * 1.6)
    }

    private func insertSignatureImageTYV(_ imageTYV: UIImage, kindTYV: RecordTYVOverlayKind) {
        Task {
            do {
                let fileNameTYV = try await modelTYV.fileStoreTYV.writeImageTYV(image: imageTYV)
                var overlayTYV = RecordTYVOverlay(kind: kindTYV, frame: RecordTYVRect(x: 0.2, y: 0.55, width: 0.55, height: 0.2))
                overlayTYV.imageFileName = fileNameTYV
                appendOverlayTYV(overlayTYV)
            } catch {
                errorMessageTYV = error.localizedDescription
            }
        }
    }

    private func insertTextTYV() {
        let trimmedTYV = textTYV.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTYV.isEmpty else { return }
        var overlayTYV = RecordTYVOverlay(kind: .text, text: trimmedTYV, fontFamily: fontNameTYV, fontSize: fontSizeTYV, colorHex: colorHexTYV,
                                          frame: RecordTYVRect(x: 0.2, y: 0.55, width: 0.6, height: 0.18))
        overlayTYV.createdAt = Date()
        appendOverlayTYV(overlayTYV)
    }

    private func insertCheckTYV() {
        var overlayTYV = RecordTYVOverlay(kind: .check, text: ["✓", "•", "-"][checkStyleTYV], fontSize: 32,
                                          frame: RecordTYVRect(x: 0.3, y: 0.5, width: 0.12, height: 0.08))
        overlayTYV.checkStyle = checkStyleTYV
        appendOverlayTYV(overlayTYV)
    }

    private func insertDateTYV() {
        let formatterTYV = DateFormatter()
        let formatsTYV = ["yyyy/MM/dd", "MMMM d, yyyy", "dd/MM/yyyy"]
        formatterTYV.dateFormat = formatsTYV[min(dateFormatTYV, formatsTYV.count - 1)]
        var textTYV = formatterTYV.string(from: selectedDateTYV)
        if includeTimeTYV {
            let timeFormatterTYV = DateFormatter()
            timeFormatterTYV.dateFormat = "HH:mm"
            textTYV += "  " + timeFormatterTYV.string(from: selectedDateTYV)
        }
        var overlayTYV = RecordTYVOverlay(kind: .date, text: textTYV, fontSize: 22,
                                          frame: RecordTYVRect(x: 0.3, y: 0.6, width: 0.45, height: 0.1))
        overlayTYV.dateFormat = dateFormatTYV
        overlayTYV.dateStyle = dateStyleTYV
        overlayTYV.includeTime = includeTimeTYV
        appendOverlayTYV(overlayTYV)
    }

    private func appendOverlayTYV(_ overlayTYV: RecordTYVOverlay) {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { return }
        var pagesTYV = documentTYV.pages
        pagesTYV[pageIndexTYV].overlays.append(overlayTYV)
        Task {
            _ = await modelTYV.updatePagesTYV(documentIDTYV: documentIDTYV, pagesTYV: pagesTYV)
            showTextSheetTYV = false
            showDateSheetTYV = false
            modelTYV.showToastTYV("签名内容已添加到页面")
        }
    }

    private func saveSignatureTYV() {
        guard let documentTYV else { onCloseTYV(); return }
        Task {
            var updatedTYV = documentTYV
            updatedTYV.content = "annotation"
            _ = await modelTYV.updateDocumentTYV(updatedTYV)
            onCloseTYV()
        }
    }

    private var textSignatureSheetTYV: some View {
        NavigationStack {
            Form {
                Section("签名文字") { TextField("输入姓名", text: $textTYV) }
                Section("字体") {
                    Picker("字体", selection: $fontNameTYV) {
                        ForEach(CatalogTYV.fontsTYV) { fontTYV in
                            Text(fontTYV.nameTYV).tag(fontTYV.filenameTYV)
                        }
                    }
                }
                Section("字号") {
                    Slider(value: $fontSizeTYV, in: 12...72, step: 1)
                }
                Section("颜色") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6)) {
                        ForEach(CatalogTYV.colorsTYV.filter { $0 != "color_wheel" }, id: \.self) { hexTYV in
                            Button { colorHexTYV = hexTYV } label: {
                                Circle().fill(Color(uiColor: UIColor.tyvHex(hexTYV))).frame(width: 30, height: 30)
                                    .overlay(Circle().stroke(colorHexTYV == hexTYV ? Color.tyvPrimary : Color.clear, lineWidth: 2))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("文字签名")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { showTextSheetTYV = false } }
                ToolbarItem(placement: .topBarTrailing) { Button("完成") { insertTextTYV() } }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var dateSignatureSheetTYV: some View {
        NavigationStack {
            Form {
                Section("日期") { DatePicker("日期", selection: $selectedDateTYV, displayedComponents: .date) }
                Section("格式") {
                    Picker("格式", selection: $dateFormatTYV) {
                        Text("yyyy/MM/dd").tag(0)
                        Text("MMMM d, yyyy").tag(1)
                        Text("dd/MM/yyyy").tag(2)
                    }
                    .pickerStyle(.segmented)
                }
                Section("样式") {
                    Picker("样式", selection: $dateStyleTYV) {
                        Text("常规").tag(0)
                        Text("强调").tag(1)
                    }
                    .pickerStyle(.segmented)
                }
                Section {
                    Toggle("是否含时间", isOn: $includeTimeTYV)
                }
            }
            .navigationTitle("日期签名")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { showDateSheetTYV = false } }
                ToolbarItem(placement: .topBarTrailing) { Button("完成") { insertDateTYV() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

struct SecureShieldTYV: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let containerTYV = UIView(frame: .zero)
        containerTYV.backgroundColor = .clear
        containerTYV.isUserInteractionEnabled = false
        let fieldTYV = UITextField()
        fieldTYV.isSecureTextEntry = true
        fieldTYV.isUserInteractionEnabled = false
        fieldTYV.backgroundColor = .clear
        fieldTYV.translatesAutoresizingMaskIntoConstraints = false
        containerTYV.addSubview(fieldTYV)
        NSLayoutConstraint.activate([
            fieldTYV.leadingAnchor.constraint(equalTo: containerTYV.leadingAnchor),
            fieldTYV.trailingAnchor.constraint(equalTo: containerTYV.trailingAnchor),
            fieldTYV.topAnchor.constraint(equalTo: containerTYV.topAnchor),
            fieldTYV.bottomAnchor.constraint(equalTo: containerTYV.bottomAnchor)
        ])
        return containerTYV
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

// MARK: - 水印

struct WatermarkTYVView: View {
    let documentIDTYV: UUID
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @State private var textTYV = ""
    @State private var messageTYV: String?

    private var documentTYV: RecordTYVDocument? { modelTYV.documentTYV(idTYV: documentIDTYV) }

    var body: some View {
        NavigationStack {
            Form {
                Section("水印文字") {
                    TextField("输入水印文字", text: $textTYV)
                }
                Section {
                    Button("应用到所有页面") { applyWatermarkTYV() }
                        .foregroundStyle(Color.tyvPrimary)
                    Button("移除水印", role: .destructive) { removeWatermarkTYV() }
                }
                if let messageTYV {
                    Text(messageTYV).font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                }
            }
            .navigationTitle("水印")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭") { onCloseTYV() } } }
        }
        .onAppear { textTYV = documentTYV?.watermarkTextTYV ?? PreferencesTYV.watermarkTextTYV }
        .tyvPaywallCover()
    }

    private func applyWatermarkTYV() {
        let trimmedTYV = textTYV.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTYV.isEmpty else { messageTYV = "请输入水印文字"; return }
        actionsTYV.requirePremiumTYV(sourceTYV: "watermark") {
            guard let documentTYV else { return }
            var pagesTYV = documentTYV.pages
            for indexTYV in pagesTYV.indices {
                pagesTYV[indexTYV].overlays.removeAll { $0.kind == .watermark }
                var overlayTYV = RecordTYVOverlay(kind: .watermark, text: trimmedTYV, opacity: 0.5,
                                                  frame: RecordTYVRect(x: 0.2, y: 0.4, width: 0.6, height: 0.2))
                overlayTYV.colorHex = "#2C2C2E"
                pagesTYV[indexTYV].overlays.append(overlayTYV)
            }
            var updatedDocTYV = documentTYV
            updatedDocTYV.watermarkTextTYV = trimmedTYV
            PreferencesTYV.watermarkTextTYV = trimmedTYV
            Task {
                _ = await modelTYV.updateDocumentTYV(updatedDocTYV)
                _ = await modelTYV.updatePagesTYV(documentIDTYV: documentTYV.id, pagesTYV: pagesTYV)
                modelTYV.showToastTYV("水印已添加到所有页面")
                onCloseTYV()
            }
        }
    }

    private func removeWatermarkTYV() {
        guard let documentTYV else { return }
        var pagesTYV = documentTYV.pages
        for indexTYV in pagesTYV.indices {
            pagesTYV[indexTYV].overlays.removeAll { $0.kind == .watermark }
        }
        var updatedDocTYV = documentTYV
        updatedDocTYV.watermarkTextTYV = ""
        Task {
            _ = await modelTYV.updateDocumentTYV(updatedDocTYV)
            _ = await modelTYV.updatePagesTYV(documentIDTYV: documentTYV.id, pagesTYV: pagesTYV)
            modelTYV.showToastTYV("已移除水印")
        }
    }
}

// MARK: - 叠加层编辑

struct OverlayEditTYVView: View {
    let documentIDTYV: UUID
    let pageIndexTYV: Int
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @State private var overlaysTYV: [RecordTYVOverlay] = []
    @State private var baseImageTYV: UIImage?
    @State private var selectedIDTYV: UUID?
    @State private var dragOffsetTYV: CGSize = .zero
    @State private var editingTextTYV = ""
    @State private var textEditShownTYV = false

    private var pageTYV: RecordTYVPage? {
        guard let documentTYV = modelTYV.documentTYV(idTYV: documentIDTYV),
              documentTYV.pages.indices.contains(pageIndexTYV) else { return nil }
        return documentTYV.pages[pageIndexTYV]
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button { onCloseTYV() } label: {
                        Image(systemName: "xmark").foregroundStyle(.white).font(.system(size: 16, weight: .semibold))
                            .frame(width: 38, height: 38).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    Text("编辑图层").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                    Spacer()
                    Button { saveTYV() } label: { Text("保存").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tyvPrimary) }
                        .buttonStyle(.plain)
                }
                .padding(.horizontal, 14).padding(.vertical, 8)
                GeometryReader { geometryTYV in
                    let imageRectTYV = imageRectTYV(inTYV: geometryTYV.size)
                    ZStack {
                        if let baseImageTYV {
                            Image(uiImage: baseImageTYV)
                                .resizable().aspectRatio(contentMode: .fit)
                                .frame(width: geometryTYV.size.width, height: geometryTYV.size.height)
                            ForEach(overlaysTYV) { overlayTYV in
                                overlayViewTYV(overlayTYV, imageRectTYV: imageRectTYV)
                            }
                        } else {
                            ProgressView().tint(.white)
                        }
                    }
                }
                editingBarTYV
            }
        }
        .onAppear {
            overlaysTYV = pageTYV?.overlays ?? []
            loadBaseTYV()
        }
        .alert("编辑文字", isPresented: $textEditShownTYV) {
            TextField("文字内容", text: $editingTextTYV)
            Button("取消", role: .cancel) {}
            Button("保存") {
                if let selectedIDTYV, let indexTYV = overlaysTYV.firstIndex(where: { $0.id == selectedIDTYV }) {
                    overlaysTYV[indexTYV].text = editingTextTYV
                }
            }
        }
    }

    private func overlayViewTYV(_ overlayTYV: RecordTYVOverlay, imageRectTYV: CGRect) -> some View {
        let isSelectedTYV = selectedIDTYV == overlayTYV.id
        return Group {
            if let fileNameTYV = overlayTYV.imageFileName, let imageTYV = ImageTYVRenderer.loadImageTYV(fileName: fileNameTYV) {
                Image(uiImage: imageTYV).resizable().aspectRatio(contentMode: .fit)
            } else {
                Text(overlayTYV.text.isEmpty ? "文字" : overlayTYV.text)
                    .font(.system(size: overlayTYV.fontSize * imageRectTYV.width / 595.0))
                    .foregroundStyle(Color(uiColor: UIColor.tyvHex(overlayTYV.colorHex)))
                    .opacity(overlayTYV.opacity)
                    .lineLimit(3)
                    .multilineTextAlignment([.leading, .center, .trailing][min(max(overlayTYV.alignment, 0), 2)])
            }
        }
        .frame(width: max(30, overlayTYV.frame.width * imageRectTYV.width),
               height: max(24, overlayTYV.frame.height * imageRectTYV.height))
        .overlay(
            Rectangle().stroke(isSelectedTYV ? Color.tyvPrimary : Color.white.opacity(0.35), lineWidth: isSelectedTYV ? 2 : 0.5)
        )
        .position(x: imageRectTYV.minX + (overlayTYV.frame.x + overlayTYV.frame.width / 2) * imageRectTYV.width,
                  y: imageRectTYV.minY + (overlayTYV.frame.y + overlayTYV.frame.height / 2) * imageRectTYV.height)
        .gesture(
            DragGesture()
                .onChanged { valueTYV in
                    guard let indexTYV = overlaysTYV.firstIndex(where: { $0.id == overlayTYV.id }) else { return }
                    overlaysTYV[indexTYV].frame.x = min(max(overlaysTYV[indexTYV].frame.x + valueTYV.translation.width / imageRectTYV.width, 0), 0.98)
                    overlaysTYV[indexTYV].frame.y = min(max(overlaysTYV[indexTYV].frame.y + valueTYV.translation.height / imageRectTYV.height, 0), 0.98)
                }
        )
        .onTapGesture {
            selectedIDTYV = overlayTYV.id
        }
    }

    private var editingBarTYV: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                Button {
                    guard let selectedIDTYV, let indexTYV = overlaysTYV.firstIndex(where: { $0.id == selectedIDTYV }) else { return }
                    overlaysTYV[indexTYV].rotation += 15
                } label: { Label("旋转", systemImage: "rotate.right") }
                Button {
                    guard let selectedIDTYV, let indexTYV = overlaysTYV.firstIndex(where: { $0.id == selectedIDTYV }) else { return }
                    overlaysTYV[indexTYV].frame.width = min(0.98, overlaysTYV[indexTYV].frame.width * 1.15)
                    overlaysTYV[indexTYV].frame.height = min(0.98, overlaysTYV[indexTYV].frame.height * 1.15)
                } label: { Label("放大", systemImage: "plus.magnifyingglass") }
                Button {
                    guard let selectedIDTYV, let indexTYV = overlaysTYV.firstIndex(where: { $0.id == selectedIDTYV }) else { return }
                    overlaysTYV[indexTYV].frame.width = max(0.05, overlaysTYV[indexTYV].frame.width / 1.15)
                    overlaysTYV[indexTYV].frame.height = max(0.05, overlaysTYV[indexTYV].frame.height / 1.15)
                } label: { Label("缩小", systemImage: "minus.magnifyingglass") }
                Button {
                    guard let selectedIDTYV, let indexTYV = overlaysTYV.firstIndex(where: { $0.id == selectedIDTYV }) else { return }
                    editingTextTYV = overlaysTYV[indexTYV].text
                    textEditShownTYV = true
                } label: { Label("文字", systemImage: "textformat") }
                Button {
                    guard let selectedIDTYV else { return }
                    overlaysTYV.removeAll { $0.id == selectedIDTYV }
                    self.selectedIDTYV = nil
                } label: { Label("删除", systemImage: "trash") }
            }
            .font(.system(size: 11))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            Text("拖动图层移动位置，选中后可旋转、缩放或删除")
                .font(.system(size: 10)).foregroundStyle(.white.opacity(0.5))
                .padding(.bottom, 8)
        }
        .frame(maxWidth: .infinity)
        .background(Color.black)
    }

    private func imageRectTYV(inTYV sizeTYV: CGSize) -> CGRect {
        guard let baseImageTYV else { return CGRect(origin: .zero, size: sizeTYV) }
        let scaleTYV = min(sizeTYV.width / baseImageTYV.size.width, sizeTYV.height / baseImageTYV.size.height)
        let fittedTYV = CGSize(width: baseImageTYV.size.width * scaleTYV, height: baseImageTYV.size.height * scaleTYV)
        return CGRect(x: (sizeTYV.width - fittedTYV.width) / 2, y: (sizeTYV.height - fittedTYV.height) / 2,
                      width: fittedTYV.width, height: fittedTYV.height)
    }

    private func loadBaseTYV() {
        guard let pageTYV else { return }
        Task {
            let imageTYV = await Task.detached(priority: .userInitiated) { () -> UIImage? in
                guard let sourceTYV = ImageTYVRenderer.imageTYV(forTYVPage: pageTYV) else { return nil }
                let rotatedTYV = ImageTYVRenderer.rotatedImageTYV(sourceTYV, degreesTYV: pageTYV.rotation)
                let croppedTYV = ImageTYVRenderer.croppedImageTYV(rotatedTYV, quadTYV: pageTYV.cropPoints)
                let filteredTYV = ImageTYVRenderer.filteredImageTYV(croppedTYV, filterIDTYV: pageTYV.filterID, brightnessTYV: pageTYV.brightness, contrastTYV: pageTYV.contrast)
                let erasedTYV = ImageTYVRenderer.applyingEraserTYV(filteredTYV, strokesTYV: pageTYV.eraseStrokes)
                return ImageTYVRenderer.downsampledTYV(erasedTYV, maxPixelTYV: 1600)
            }.value
            baseImageTYV = imageTYV
        }
    }

    private func saveTYV() {
        guard let documentTYV = modelTYV.documentTYV(idTYV: documentIDTYV),
              documentTYV.pages.indices.contains(pageIndexTYV) else { onCloseTYV(); return }
        var pagesTYV = documentTYV.pages
        pagesTYV[pageIndexTYV].overlays = overlaysTYV
        Task {
            _ = await modelTYV.updatePagesTYV(documentIDTYV: documentIDTYV, pagesTYV: pagesTYV)
            onCloseTYV()
        }
    }
}
