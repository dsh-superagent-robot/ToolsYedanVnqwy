// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI

struct CropTYVView: View {
    let documentIDTYV: UUID
    let pageIndexTYV: Int
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @State private var baseImageTYV: UIImage?
    @State private var quadTYV: [RecordTYVPoint] = RecordTYVPoint.insetSquare
    @State private var rotationTYV = 0
    @State private var angleStackTYV: [Int] = []
    @State private var showDeleteConfirmTYV = false
    @State private var draggingIndexTYV: Int?
    @State private var isLoadingTYV = true

    private var documentTYV: RecordTYVDocument? { modelTYV.documentTYV(idTYV: documentIDTYV) }

    private var pageTYV: RecordTYVPage? {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { return nil }
        return documentTYV.pages[pageIndexTYV]
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                headerTYV
                GeometryReader { geometryTYV in
                    ZStack {
                        if let baseImageTYV {
                            let fittedTYV = fittedRectTYV(imageSizeTYV: baseImageTYV.size, inTYV: geometryTYV.size)
                            Image(uiImage: baseImageTYV)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: geometryTYV.size.width, height: geometryTYV.size.height)
                            cropOverlayTYV(fittedTYV: fittedTYV)
                                .frame(width: geometryTYV.size.width, height: geometryTYV.size.height)
                        } else if isLoadingTYV {
                            ProgressView().tint(.white)
                        }
                    }
                }
                bottomBarTYV
            }
        }
        .onAppear(perform: loadPageTYV)
        .alert("删除页面", isPresented: $showDeleteConfirmTYV) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) { deleteCurrentPageTYV() }
        } message: {
            Text("删除后无法恢复，确定要删除吗？")
        }
    }

    private var headerTYV: some View {
        HStack {
            Button { onCloseTYV() } label: {
                Image(systemName: "xmark").foregroundStyle(.white).font(.system(size: 16, weight: .semibold))
                    .frame(width: 38, height: 38).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Spacer()
            Text("裁剪与透视").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
            Spacer()
            Button { applyTYV() } label: {
                Text("应用").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.black)
    }

    private func cropOverlayTYV(fittedTYV: CGRect) -> some View {
        ZStack {
            Path { pathTYV in
                pathTYV.addRect(CGRect(origin: .zero, size: CGSize(width: fittedTYV.maxX + 200, height: fittedTYV.maxY + 200)))
                pathTYV.addPath(quadPathTYV(inTYV: fittedTYV))
            }
            .fill(Color.black.opacity(0.5), style: FillStyle(eoFill: true))

            quadPathTYV(inTYV: fittedTYV)
                .stroke(Color.tyvCropBorder, lineWidth: 2)

            ForEach(0..<4, id: \.self) { indexTYV in
                let pointTYV = pointTYV(indexTYV, inTYV: fittedTYV)
                Circle()
                    .fill(Color.white)
                    .overlay(Circle().stroke(Color.tyvCropBorder, lineWidth: 2))
                    .frame(width: 22, height: 22)
                    .position(pointTYV)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { valueTYV in
                                draggingIndexTYV = indexTYV
                                updateQuadTYV(indexTYV, locationTYV: valueTYV.location, inTYV: fittedTYV)
                            }
                            .onEnded { _ in draggingIndexTYV = nil }
                    )
            }
            ForEach(0..<4, id: \.self) { indexTYV in
                let startTYV = pointTYV(indexTYV, inTYV: fittedTYV)
                let endTYV = pointTYV((indexTYV + 1) % 4, inTYV: fittedTYV)
                Circle()
                    .fill(Color.tyvCropBorder)
                    .frame(width: 7, height: 7)
                    .position(x: (startTYV.x + endTYV.x) / 2, y: (startTYV.y + endTYV.y) / 2)
            }
        }
    }

    private func quadPathTYV(inTYV rectTYV: CGRect) -> Path {
        var pathTYV = Path()
        guard quadTYV.count == 4 else { return pathTYV }
        pathTYV.move(to: pointTYV(0, inTYV: rectTYV))
        for indexTYV in 1..<4 {
            pathTYV.addLine(to: pointTYV(indexTYV, inTYV: rectTYV))
        }
        pathTYV.closeSubpath()
        return pathTYV
    }

    private func pointTYV(_ indexTYV: Int, inTYV rectTYV: CGRect) -> CGPoint {
        guard quadTYV.indices.contains(indexTYV) else { return .zero }
        let pointTYV = quadTYV[indexTYV]
        return CGPoint(x: rectTYV.minX + rectTYV.width * pointTYV.x,
                       y: rectTYV.minY + rectTYV.height * pointTYV.y)
    }

    private func fittedRectTYV(imageSizeTYV: CGSize, inTYV containerTYV: CGSize) -> CGRect {
        guard imageSizeTYV.width > 0, imageSizeTYV.height > 0 else { return .zero }
        let insetTYV: CGFloat = 24
        let scaleTYV = min((containerTYV.width - insetTYV * 2) / imageSizeTYV.width,
                           (containerTYV.height - insetTYV * 2) / imageSizeTYV.height)
        let sizeTYV = CGSize(width: imageSizeTYV.width * scaleTYV, height: imageSizeTYV.height * scaleTYV)
        return CGRect(x: (containerTYV.width - sizeTYV.width) / 2, y: (containerTYV.height - sizeTYV.height) / 2,
                      width: sizeTYV.width, height: sizeTYV.height)
    }

    private func updateQuadTYV(_ indexTYV: Int, locationTYV: CGPoint, inTYV rectTYV: CGRect) {
        guard rectTYV.width > 0, rectTYV.height > 0 else { return }
        let xTYV = min(max((locationTYV.x - rectTYV.minX) / rectTYV.width, 0), 1)
        let yTYV = min(max((locationTYV.y - rectTYV.minY) / rectTYV.height, 0), 1)
        guard quadTYV.indices.contains(indexTYV) else { return }
        quadTYV[indexTYV] = RecordTYVPoint(x: xTYV, y: yTYV)
    }

    private var bottomBarTYV: some View {
        HStack(spacing: 22) {
            Button { rotateTYV(-90) } label: {
                VStack(spacing: 3) {
                    Image(systemName: "rotate.left").font(.system(size: 20))
                    Text("左旋").font(.system(size: 9))
                }
            }
            Button { undoRotationTYV() } label: {
                VStack(spacing: 3) { Image(systemName: "arrow.uturn.backward").font(.system(size: 20)); Text("撤销").font(.system(size: 9)) }
            }
            .disabled(angleStackTYV.isEmpty)
            Button { rotateTYV(90) } label: {
                VStack(spacing: 3) { Image(systemName: "rotate.right").font(.system(size: 20)); Text("右旋").font(.system(size: 9)) }
            }
            Button { showDeleteConfirmTYV = true } label: {
                VStack(spacing: 3) { Image(systemName: "trash").font(.system(size: 20)); Text("删除").font(.system(size: 9)) }
            }
            Button { previousPageTYV() } label: {
                VStack(spacing: 3) { Image(systemName: "chevron.left").font(.system(size: 20)); Text("上一页").font(.system(size: 9)) }
            }
            .disabled(pageIndexTYV == 0)
            Button { nextPageTYV() } label: {
                VStack(spacing: 3) { Image(systemName: "chevron.right").font(.system(size: 20)); Text("下一页").font(.system(size: 9)) }
            }
            .disabled((documentTYV?.pages.count ?? 1) <= pageIndexTYV + 1)
        }
        .foregroundStyle(.white)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(Color.black)
    }

    private func loadPageTYV() {
        guard let pageTYV, let originalTYV = ImageTYVRenderer.imageTYV(forTYVPage: pageTYV) else {
            isLoadingTYV = false
            return
        }
        rotationTYV = pageTYV.rotation
        quadTYV = pageTYV.cropPoints.count == 4 ? pageTYV.cropPoints : EditTYVRules.defaultQuadTYV(fromGalleryTYV: false)
        if EditTYVRules.isTYVDegenerateQuad(quadTYV) {
            quadTYV = EditTYVRules.defaultQuadTYV(fromGalleryTYV: false)
        }
        baseImageTYV = ImageTYVRenderer.rotatedImageTYV(originalTYV, degreesTYV: rotationTYV)
        isLoadingTYV = false
    }

    private func regenerateBaseTYV() {
        guard let pageTYV, let originalTYV = ImageTYVRenderer.imageTYV(forTYVPage: pageTYV) else { return }
        baseImageTYV = ImageTYVRenderer.rotatedImageTYV(originalTYV, degreesTYV: rotationTYV)
    }

    private func rotateTYV(_ deltaTYV: Int) {
        angleStackTYV.append(rotationTYV)
        rotationTYV = ((rotationTYV + deltaTYV) % 360 + 360) % 360
        regenerateBaseTYV()
    }

    private func undoRotationTYV() {
        guard let lastTYV = angleStackTYV.popLast() else { return }
        rotationTYV = lastTYV
        regenerateBaseTYV()
    }

    private func previousPageTYV() {
        // 裁剪页内部翻页不在本页承载，返回编辑宿主切换页；保持当前编辑结果不写回。
        onCloseTYV()
    }

    private func nextPageTYV() {
        onCloseTYV()
    }

    private func applyTYV() {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { onCloseTYV(); return }
        var pagesTYV = documentTYV.pages
        pagesTYV[pageIndexTYV].cropPoints = quadTYV
        pagesTYV[pageIndexTYV].rotation = rotationTYV
        Task {
            _ = await modelTYV.updatePagesTYV(documentIDTYV: documentIDTYV, pagesTYV: pagesTYV)
            onCloseTYV()
        }
    }

    private func deleteCurrentPageTYV() {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { return }
        var pagesTYV = documentTYV.pages
        let removedTYV = pagesTYV.remove(at: pageIndexTYV)
        Task {
            if await modelTYV.updatePagesTYV(documentIDTYV: documentIDTYV, pagesTYV: pagesTYV) {
                await modelTYV.fileStoreTYV.removeImageTYV(fileName: removedTYV.imageFileName)
                onCloseTYV()
            }
        }
    }
}
