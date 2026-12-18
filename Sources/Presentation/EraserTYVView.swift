// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI

struct EraserTYVView: View {
    let documentIDTYV: UUID
    let pageIndexTYV: Int
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @State private var pageIdxTYV = 0
    @State private var baseImageTYV: UIImage?
    @State private var strokesTYV: [RecordTYVEraseStroke] = []
    @State private var undoStackTYV: [[RecordTYVEraseStroke]] = []
    @State private var redoStackTYV: [[RecordTYVEraseStroke]] = []
    @State private var brushSliderTYV = (36.0 - 10.0) / 50.0
    @State private var isEraseModeTYV = true
    @State private var currentStrokeTYV: RecordTYVEraseStroke?
    @State private var showTutorialTYV = false
    @State private var touchLocationTYV: CGPoint?
    @State private var isDraggingTYV = false
    @State private var pageStrokesTYV: [UUID: [RecordTYVEraseStroke]] = [:]

    private var documentTYV: RecordTYVDocument? { modelTYV.documentTYV(idTYV: documentIDTYV) }
    private var brushWidthTYV: Double { 10 + 50 * brushSliderTYV }
    private var pageTYV: RecordTYVPage? {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIdxTYV) else { return nil }
        return documentTYV.pages[pageIdxTYV]
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                topBarTYV
                GeometryReader { geometryTYV in
                    ZStack {
                        if let baseImageTYV {
                            let imageRectTYV = fittedRectTYV(imageSizeTYV: baseImageTYV.size, containerTYV: geometryTYV.size)
                            Image(uiImage: baseImageTYV)
                                .resizable().aspectRatio(contentMode: .fit)
                                .frame(width: geometryTYV.size.width, height: geometryTYV.size.height)
                            Canvas { contextTYV, _ in
                                for strokeTYV in strokesTYV + (currentStrokeTYV.map { [$0] } ?? []) {
                                    var pathTYV = Path()
                                    guard let firstTYV = strokeTYV.points.first else { continue }
                                    func canvasPointTYV(_ point: RecordTYVPoint) -> CGPoint {
                                        CGPoint(x: imageRectTYV.minX + point.x * imageRectTYV.width,
                                                y: imageRectTYV.minY + point.y * imageRectTYV.height)
                                    }
                                    pathTYV.move(to: canvasPointTYV(firstTYV))
                                    for pointTYV in strokeTYV.points.dropFirst() {
                                        pathTYV.addLine(to: canvasPointTYV(pointTYV))
                                    }
                                    let colorTYV = strokeTYV.erase ? Color.tyvMaskBlue : Color.white.opacity(0.5)
                                    contextTYV.stroke(pathTYV, with: .color(colorTYV),
                                                      style: StrokeStyle(lineWidth: CGFloat(strokeTYV.width) * imageRectTYV.width / 595.0,
                                                                         lineCap: .round, lineJoin: .round))
                                }
                            }
                            .frame(width: geometryTYV.size.width, height: geometryTYV.size.height)
                            if let touchLocationTYV {
                                Circle()
                                    .stroke(Color.tyvPrimary, lineWidth: 1.5)
                                    .frame(width: brushWidthTYV, height: brushWidthTYV)
                                    .position(touchLocationTYV)
                                    .allowsHitTesting(false)
                            }
                            Color.clear
                                .contentShape(Rectangle())
                                .gesture(
                                    DragGesture(minimumDistance: 0)
                                        .onChanged { valueTYV in
                                            let pointTYV = normalizeTYV(valueTYV.location, inTYV: imageRectTYV)
                                            touchLocationTYV = valueTYV.location
                                            isDraggingTYV = true
                                            if currentStrokeTYV == nil {
                                                currentStrokeTYV = RecordTYVEraseStroke(points: [pointTYV], width: brushWidthTYV, erase: isEraseModeTYV)
                                            } else {
                                                currentStrokeTYV?.points.append(pointTYV)
                                            }
                                        }
                                        .onEnded { _ in
                                            if let strokeTYV = currentStrokeTYV, strokeTYV.points.count >= 1 {
                                                undoStackTYV.append(strokesTYV)
                                                redoStackTYV = []
                                                strokesTYV.append(strokeTYV)
                                            }
                                            currentStrokeTYV = nil
                                            touchLocationTYV = nil
                                            isDraggingTYV = false
                                        }
                                )
                        } else {
                            ProgressView().tint(.white)
                        }
                    }
                }
                bottomBarTYV
            }
            if showTutorialTYV {
                ZStack {
                    Color.tyvHex("#333333").opacity(0.75).ignoresSafeArea()
                    VStack(spacing: 18) {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 60, weight: .light))
                            .foregroundStyle(Color.tyvPrimary)
                        Text("选择要擦除的区域")
                            .font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
                        Button("开始使用") {
                            PreferencesTYV.hasSeenEraserTutorialTYV = true
                            showTutorialTYV = false
                        }
                        .buttonStyle(TYVPrimaryButtonStyle())
                        .padding(.horizontal, 50)
                    }
                }
            }
        }
        .onAppear {
            pageIdxTYV = pageIndexTYV
            loadStrokesTYV()
            showTutorialTYV = !PreferencesTYV.hasSeenEraserTutorialTYV
        }
    }

    private var topBarTYV: some View {
        HStack(spacing: 12) {
            Button { saveAndCloseTYV() } label: {
                Image(systemName: "chevron.left").foregroundStyle(.white).font(.system(size: 17, weight: .semibold))
                    .frame(width: 34, height: 34).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            HStack(spacing: 8) {
                modeButtonTYV("擦除", eraseTYV: true)
                modeButtonTYV("还原", eraseTYV: false)
            }
            Spacer()
            Button { previousPageTYV() } label: { Image(systemName: "chevron.left").foregroundStyle(.white.opacity(pageIdxTYV == 0 ? 0.3 : 1)) }
                .buttonStyle(.plain).disabled(pageIdxTYV == 0)
            Text("\(pageIdxTYV + 1) / \(documentTYV?.pages.count ?? 1)").font(.system(size: 12)).foregroundStyle(.white)
            Button { nextPageTYV() } label: { Image(systemName: "chevron.right").foregroundStyle(.white.opacity((documentTYV?.pages.count ?? 1) <= pageIdxTYV + 1 ? 0.3 : 1)) }
                .buttonStyle(.plain).disabled((documentTYV?.pages.count ?? 1) <= pageIdxTYV + 1)
            Button { saveAndCloseTYV() } label: {
                Text("保存").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14).padding(.vertical, 8)
    }

    private func modeButtonTYV(_ titleTYV: String, eraseTYV: Bool) -> some View {
        Button {
            saveCurrentPageStrokesTYV()
            isEraseModeTYV = eraseTYV
        } label: {
            Text(titleTYV)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isEraseModeTYV == eraseTYV ? .white : .white.opacity(0.5))
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(Capsule().fill(isEraseModeTYV == eraseTYV ? Color.tyvPrimary : Color.white.opacity(0.1)))
        }
        .buttonStyle(.plain)
    }

    private var bottomBarTYV: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: "circle.fill").font(.system(size: 8)).foregroundStyle(.white.opacity(0.6))
                Slider(value: $brushSliderTYV, in: 0...1)
                    .tint(Color.tyvPrimary)
                    .onChange(of: brushSliderTYV) { _ in
                        strokeHistoryRefreshTYV()
                    }
                Image(systemName: "circle.fill").font(.system(size: 16)).foregroundStyle(.white.opacity(0.6))
                Text("\(Int(brushWidthTYV))").font(.system(size: 11)).foregroundStyle(.white.opacity(0.7)).frame(width: 26)
            }
            HStack(spacing: 26) {
                Button { undoActionTYV() } label: {
                    Label("撤销", systemImage: "arrow.uturn.backward")
                }
                .disabled(undoStackTYV.isEmpty)
                Button { redoActionTYV() } label: {
                    Label("重做", systemImage: "arrow.uturn.forward")
                }
                .disabled(redoStackTYV.isEmpty)
                Spacer()
                Text(isEraseModeTYV ? "擦除模式" : "还原模式").font(.system(size: 11)).foregroundStyle(.white.opacity(0.6))
            }
            .font(.system(size: 13))
            .foregroundStyle(.white)
        }
        .padding(.horizontal, 18).padding(.vertical, 12)
        .background(Color.black)
    }

    private func strokeHistoryRefreshTYV() {}
    private func undoActionTYV() {
        guard let previousTYV = undoStackTYV.popLast() else { return }
        redoStackTYV.append(strokesTYV)
        strokesTYV = previousTYV
    }

    private func redoActionTYV() {
        guard let nextTYV = redoStackTYV.popLast() else { return }
        undoStackTYV.append(strokesTYV)
        strokesTYV = nextTYV
    }

    private func fittedRectTYV(imageSizeTYV: CGSize, containerTYV: CGSize) -> CGRect {
        guard imageSizeTYV.width > 0, imageSizeTYV.height > 0 else { return .zero }
        let scaleTYV = min(containerTYV.width / imageSizeTYV.width, containerTYV.height / imageSizeTYV.height)
        let sizeTYV = CGSize(width: imageSizeTYV.width * scaleTYV, height: imageSizeTYV.height * scaleTYV)
        return CGRect(x: (containerTYV.width - sizeTYV.width) / 2, y: (containerTYV.height - sizeTYV.height) / 2,
                      width: sizeTYV.width, height: sizeTYV.height)
    }

    private func normalizeTYV(_ locationTYV: CGPoint, inTYV rectTYV: CGRect) -> RecordTYVPoint {
        guard rectTYV.width > 0, rectTYV.height > 0 else { return RecordTYVPoint(x: 0, y: 0) }
        let xTYV = min(max((locationTYV.x - rectTYV.minX) / rectTYV.width, 0), 1)
        let yTYV = min(max((locationTYV.y - rectTYV.minY) / rectTYV.height, 0), 1)
        return RecordTYVPoint(x: xTYV, y: yTYV)
    }

    private func loadStrokesTYV() {
        guard let pageTYV else { return }
        if let storedTYV = pageStrokesTYV[pageTYV.id] {
            strokesTYV = storedTYV
        } else {
            strokesTYV = pageTYV.eraseStrokes
        }
        undoStackTYV = []
        redoStackTYV = []
        Task {
            let imageTYV = await Task.detached(priority: .userInitiated) { () -> UIImage? in
                guard let sourceTYV = ImageTYVRenderer.imageTYV(forTYVPage: pageTYV) else { return nil }
                let rotatedTYV = ImageTYVRenderer.rotatedImageTYV(sourceTYV, degreesTYV: pageTYV.rotation)
                let croppedTYV = ImageTYVRenderer.croppedImageTYV(rotatedTYV, quadTYV: pageTYV.cropPoints)
                let filteredTYV = ImageTYVRenderer.filteredImageTYV(croppedTYV, filterIDTYV: pageTYV.filterID, brightnessTYV: pageTYV.brightness, contrastTYV: pageTYV.contrast)
                return ImageTYVRenderer.downsampledTYV(filteredTYV, maxPixelTYV: 1600)
            }.value
            baseImageTYV = imageTYV
        }
    }

    private func saveCurrentPageStrokesTYV() {
        guard let pageTYV else { return }
        pageStrokesTYV[pageTYV.id] = strokesTYV
        pageStrokesTYV[pageTYV.id] = strokesTYV
    }

    private func previousPageTYV() {
        guard pageIdxTYV > 0 else { return }
        saveCurrentPageStrokesTYV()
        pageIdxTYV -= 1
        loadStrokesTYV()
    }

    private func nextPageTYV() {
        guard let documentTYV, pageIdxTYV + 1 < documentTYV.pages.count else { return }
        saveCurrentPageStrokesTYV()
        pageIdxTYV += 1
        loadStrokesTYV()
    }

    private func saveAndCloseTYV() {
        saveCurrentPageStrokesTYV()
        guard let documentTYV else { onCloseTYV(); return }
        var pagesTYV = documentTYV.pages
        for indexTYV in pagesTYV.indices {
            if let storedTYV = pageStrokesTYV[pagesTYV[indexTYV].id] {
                pagesTYV[indexTYV].eraseStrokes = storedTYV
            }
        }
        Task {
            _ = await modelTYV.updatePagesTYV(documentIDTYV: documentIDTYV, pagesTYV: pagesTYV)
            onCloseTYV()
        }
    }
}

extension Color {
    static func tyvHex(_ hexTYV: String) -> Color {
        Color(uiColor: UIColor.tyvHex(hexTYV))
    }
}
