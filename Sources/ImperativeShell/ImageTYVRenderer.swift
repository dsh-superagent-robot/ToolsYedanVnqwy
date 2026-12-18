// Architecture: FunctionalCoreShell
// Layer: Application / Image processing
import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins
import Vision

struct SendableTYVImage: @unchecked Sendable {
    let imageTYV: UIImage
}

enum ImageTYVRenderer {
    static let ciContextTYV = CIContext(options: [.useSoftwareRenderer: false])

    // MARK: - 读取

    static func loadImageTYV(fileName: String) -> UIImage? {
        UIImage(contentsOfFile: TYVLocations.pageImageURL(fileName: fileName).path)
    }

    static func imageTYV(forTYVPage page: RecordTYVPage) -> UIImage? {
        loadImageTYV(fileName: page.imageFileName)
    }

    static func thumbnailTYV(forTYVPage page: RecordTYVPage, maxPixelTYV: CGFloat = 320) -> UIImage? {
        guard let imageTYV = imageTYV(forTYVPage: page) else { return nil }
        let widthTYV = max(imageTYV.size.width, 1)
        let heightTYV = max(imageTYV.size.height, 1)
        let ratioTYV = min(1, maxPixelTYV / max(widthTYV, heightTYV))
        let targetTYV = CGSize(width: widthTYV * ratioTYV, height: heightTYV * ratioTYV)
        let formatTYV = UIGraphicsImageRendererFormat()
        formatTYV.scale = 1
        formatTYV.opaque = true
        return UIGraphicsImageRenderer(size: targetTYV, format: formatTYV).image { _ in
            imageTYV.draw(in: CGRect(origin: .zero, size: targetTYV))
        }
    }

    // MARK: - 裁剪 / 旋转 / 滤镜

    static func croppedImageTYV(_ imageTYV: UIImage, quadTYV: [RecordTYVPoint]) -> UIImage {
        guard quadTYV.count == 4 else { return imageTYV }
        let pointsTYV = quadTYV
        if pointsTYV == RecordTYVPoint.unitSquare { return imageTYV }
        guard let sourceTYV = CIImage(image: imageTYV) else { return imageTYV }
        let widthTYV = sourceTYV.extent.width
        let heightTYV = sourceTYV.extent.height
        func pointTYV(_ point: RecordTYVPoint) -> CGPoint {
            CGPoint(x: point.x * widthTYV, y: (1 - point.y) * heightTYV)
        }
        let filterTYV = CIFilter.perspectiveCorrection()
        filterTYV.inputImage = sourceTYV
        filterTYV.topLeft = pointTYV(pointsTYV[0])
        filterTYV.topRight = pointTYV(pointsTYV[1])
        filterTYV.bottomRight = pointTYV(pointsTYV[2])
        filterTYV.bottomLeft = pointTYV(pointsTYV[3])
        filterTYV.crop = true
        guard let outputTYV = filterTYV.outputImage,
              let cgImageTYV = ciContextTYV.createCGImage(outputTYV, from: outputTYV.extent) else {
            return imageTYV
        }
        return UIImage(cgImage: cgImageTYV, scale: 1, orientation: imageTYV.imageOrientation)
    }

    static func rotatedImageTYV(_ imageTYV: UIImage, degreesTYV: Int) -> UIImage {
        let normalizedTYV = ((degreesTYV % 360) + 360) % 360
        guard normalizedTYV != 0 else { return imageTYV }
        let radiansTYV = CGFloat(normalizedTYV) * .pi / 180
        let sourceSizeTYV = imageTYV.size
        let swapsTYV = normalizedTYV == 90 || normalizedTYV == 270
        let targetSizeTYV = swapsTYV
            ? CGSize(width: sourceSizeTYV.height, height: sourceSizeTYV.width)
            : sourceSizeTYV
        let formatTYV = UIGraphicsImageRendererFormat()
        formatTYV.scale = 1
        formatTYV.opaque = false
        return UIGraphicsImageRenderer(size: targetSizeTYV, format: formatTYV).image { contextTYV in
            let cgContextTYV = contextTYV.cgContext
            cgContextTYV.translateBy(x: targetSizeTYV.width / 2, y: targetSizeTYV.height / 2)
            cgContextTYV.rotate(by: radiansTYV)
            imageTYV.draw(in: CGRect(
                x: -sourceSizeTYV.width / 2,
                y: -sourceSizeTYV.height / 2,
                width: sourceSizeTYV.width,
                height: sourceSizeTYV.height
            ))
        }
    }

    static func filteredImageTYV(_ imageTYV: UIImage, filterIDTYV: String, brightnessTYV: Double, contrastTYV: Double) -> UIImage {
        guard let sourceTYV = CIImage(image: imageTYV) else { return imageTYV }
        var outputTYV = sourceTYV
        switch filterIDTYV {
        case "gray":
            let filterTYV = CIFilter.photoEffectMono()
            filterTYV.inputImage = outputTYV
            outputTYV = filterTYV.outputImage ?? outputTYV
        case "bw":
            let filterTYV = CIFilter.photoEffectNoir()
            filterTYV.inputImage = outputTYV
            outputTYV = filterTYV.outputImage ?? outputTYV
        case "light":
            let filterTYV = CIFilter.exposureAdjust()
            filterTYV.inputImage = outputTYV
            filterTYV.ev = 0.5
            outputTYV = filterTYV.outputImage ?? outputTYV
        case "color":
            let filterTYV = CIFilter.vibrance()
            filterTYV.inputImage = outputTYV
            filterTYV.amount = 0.35
            outputTYV = filterTYV.outputImage ?? outputTYV
        case "enhance":
            let shadowsTYV = CIFilter.highlightShadowAdjust()
            shadowsTYV.inputImage = outputTYV
            shadowsTYV.shadowAmount = 0.6
            shadowsTYV.highlightAmount = 0.9
            outputTYV = shadowsTYV.outputImage ?? outputTYV
            let controlsTYV = CIFilter.colorControls()
            controlsTYV.inputImage = outputTYV
            controlsTYV.contrast = 1.12
            controlsTYV.saturation = 1.05
            outputTYV = controlsTYV.outputImage ?? outputTYV
        case "hd":
            let sharpenTYV = CIFilter.sharpenLuminance()
            sharpenTYV.inputImage = outputTYV
            sharpenTYV.sharpness = 0.5
            outputTYV = sharpenTYV.outputImage ?? outputTYV
            let vibranceTYV = CIFilter.vibrance()
            vibranceTYV.inputImage = outputTYV
            vibranceTYV.amount = 0.2
            outputTYV = vibranceTYV.outputImage ?? outputTYV
        default:
            break
        }
        if brightnessTYV != 0 || contrastTYV != 0 {
            let controlsTYV = CIFilter.colorControls()
            controlsTYV.inputImage = outputTYV
            controlsTYV.brightness = Float(brightnessTYV / 200.0)
            controlsTYV.contrast = Float(max(0, 1 + contrastTYV / 100.0))
            outputTYV = controlsTYV.outputImage ?? outputTYV
        }
        guard outputTYV.extent.width > 0,
              let cgImageTYV = ciContextTYV.createCGImage(outputTYV, from: outputTYV.extent) else {
            return imageTYV
        }
        return UIImage(cgImage: cgImageTYV, scale: 1, orientation: imageTYV.imageOrientation)
    }

    // MARK: - 橡皮擦与叠加层

    static func applyingEraserTYV(_ imageTYV: UIImage, strokesTYV: [RecordTYVEraseStroke]) -> UIImage {
        guard !strokesTYV.isEmpty else { return imageTYV }
        let pixelWidthTYV = imageTYV.size.width
        let pixelHeightTYV = imageTYV.size.height
        let formatTYV = UIGraphicsImageRendererFormat()
        formatTYV.scale = 1
        formatTYV.opaque = true
        return UIGraphicsImageRenderer(size: CGSize(width: pixelWidthTYV, height: pixelHeightTYV), format: formatTYV).image { contextTYV in
            let rectTYV = CGRect(x: 0, y: 0, width: pixelWidthTYV, height: pixelHeightTYV)
            imageTYV.draw(in: rectTYV)
            let cgContextTYV = contextTYV.cgContext
            for strokeTYV in strokesTYV {
                guard let firstTYV = strokeTYV.points.first else { continue }
                let pathTYV = UIBezierPath()
                pathTYV.lineCapStyle = .round
                pathTYV.lineJoinStyle = .round
                pathTYV.lineWidth = strokeTYV.width * (pixelWidthTYV / 595.0)
                pathTYV.move(to: CGPoint(x: firstTYV.x * pixelWidthTYV, y: firstTYV.y * pixelHeightTYV))
                for pointTYV in strokeTYV.points.dropFirst() {
                    pathTYV.addLine(to: CGPoint(x: pointTYV.x * pixelWidthTYV, y: pointTYV.y * pixelHeightTYV))
                }
                if strokeTYV.erase {
                    UIColor.white.setStroke()
                    pathTYV.stroke()
                } else {
                    cgContextTYV.saveGState()
                    pathTYV.addClip()
                    imageTYV.draw(in: rectTYV)
                    cgContextTYV.restoreGState()
                }
            }
        }
    }

    static func applyingOverlaysTYV(_ imageTYV: UIImage, overlaysTYV: [RecordTYVOverlay]) -> UIImage {
        guard !overlaysTYV.isEmpty else { return imageTYV }
        let pixelWidthTYV = imageTYV.size.width
        let pixelHeightTYV = imageTYV.size.height
        let formatTYV = UIGraphicsImageRendererFormat()
        formatTYV.scale = 1
        formatTYV.opaque = true
        return UIGraphicsImageRenderer(size: CGSize(width: pixelWidthTYV, height: pixelHeightTYV), format: formatTYV).image { _ in
            imageTYV.draw(in: CGRect(x: 0, y: 0, width: pixelWidthTYV, height: pixelHeightTYV))
            drawOverlaysTYV(overlaysTYV, inTYV: CGSize(width: pixelWidthTYV, height: pixelHeightTYV))
        }
    }

    static func drawOverlaysTYV(_ overlaysTYV: [RecordTYVOverlay], inTYV sizeTYV: CGSize) {
        for overlayTYV in overlaysTYV {
            let frameTYV = CGRect(
                x: overlayTYV.frame.x * sizeTYV.width,
                y: overlayTYV.frame.y * sizeTYV.height,
                width: overlayTYV.frame.width * sizeTYV.width,
                height: overlayTYV.frame.height * sizeTYV.height
            )
            let scaleTYV = sizeTYV.width / 595.0
            switch overlayTYV.kind {
            case .signature, .imageSignature, .drawing:
                guard let fileNameTYV = overlayTYV.imageFileName,
                      let imageTYV = loadImageTYV(fileName: fileNameTYV) else { continue }
                imageTYV.draw(in: frameTYV, blendMode: .normal, alpha: overlayTYV.opacity)
            case .check:
                let symbolTYV = ["✓", "•", "-"][min(max(overlayTYV.checkStyle, 0), 2)]
                let fontTYV = UIFont.systemFont(ofSize: max(12, overlayTYV.fontSize * scaleTYV), weight: .bold)
                drawTextTYV(symbolTYV, fontTYV: fontTYV, colorTYV: UIColor.tyvHex(overlayTYV.colorHex),
                            frameTYV: frameTYV, alignmentTYV: overlayTYV.alignment, opacityTYV: overlayTYV.opacity,
                            underlineTYV: false)
            case .watermark:
                drawWatermarkTYV(overlayTYV.text.isEmpty ? "PDF扫描" : overlayTYV.text, inTYV: sizeTYV,
                                 colorTYV: UIColor.tyvHex(overlayTYV.colorHex))
            case .date:
                drawTextTYV(overlayTYV.text, fontTYV: fontTYV(forTYV: overlayTYV, scaleTYV: scaleTYV),
                            colorTYV: UIColor.tyvHex(overlayTYV.colorHex), frameTYV: frameTYV,
                            alignmentTYV: overlayTYV.alignment, opacityTYV: overlayTYV.opacity,
                            underlineTYV: overlayTYV.underline)
            case .text:
                drawTextTYV(overlayTYV.text, fontTYV: fontTYV(forTYV: overlayTYV, scaleTYV: scaleTYV),
                            colorTYV: UIColor.tyvHex(overlayTYV.colorHex), frameTYV: frameTYV,
                            alignmentTYV: overlayTYV.alignment, opacityTYV: overlayTYV.opacity,
                            underlineTYV: overlayTYV.underline)
            }
        }
    }

    static func fontTYV(forTYV overlay: RecordTYVOverlay, scaleTYV: CGFloat) -> UIFont {
        let sizeTYV = max(6, overlay.fontSize * scaleTYV)
        var fontTYV = UIFont(name: overlay.fontFamily, size: sizeTYV) ?? UIFont.systemFont(ofSize: sizeTYV)
        var traitsTYV: UIFontDescriptor.SymbolicTraits = []
        if overlay.bold { traitsTYV.insert(.traitBold) }
        if overlay.italic { traitsTYV.insert(.traitItalic) }
        if !traitsTYV.isEmpty, let descriptorTYV = fontTYV.fontDescriptor.withSymbolicTraits(traitsTYV) {
            fontTYV = UIFont(descriptor: descriptorTYV, size: sizeTYV)
        }
        return fontTYV
    }

    private static func drawTextTYV(
        _ textTYV: String,
        fontTYV: UIFont,
        colorTYV: UIColor,
        frameTYV: CGRect,
        alignmentTYV: Int,
        opacityTYV: Double,
        underlineTYV: Bool
    ) {
        guard !textTYV.isEmpty else { return }
        let paragraphTYV = NSMutableParagraphStyle()
        paragraphTYV.alignment = [NSTextAlignment.left, .center, .right][min(max(alignmentTYV, 0), 2)]
        paragraphTYV.lineBreakMode = .byWordWrapping
        var attributesTYV: [NSAttributedString.Key: Any] = [
            .font: fontTYV,
            .foregroundColor: colorTYV.withAlphaComponent(CGFloat(opacityTYV)),
            .paragraphStyle: paragraphTYV
        ]
        if underlineTYV { attributesTYV[.underlineStyle] = NSUnderlineStyle.single.rawValue }
        NSAttributedString(string: textTYV, attributes: attributesTYV)
            .draw(with: frameTYV, options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
    }

    private static func drawWatermarkTYV(_ textTYV: String, inTYV sizeTYV: CGSize, colorTYV: UIColor) {
        let fontTYV = UIFont.systemFont(ofSize: max(20, sizeTYV.width / 14), weight: .semibold)
        let attributesTYV: [NSAttributedString.Key: Any] = [
            .font: fontTYV,
            .foregroundColor: colorTYV.withAlphaComponent(0.22)
        ]
        let textSizeTYV = (textTYV as NSString).size(withAttributes: attributesTYV)
        guard let contextTYV = UIGraphicsGetCurrentContext() else { return }
        contextTYV.saveGState()
        contextTYV.translateBy(x: sizeTYV.width / 2, y: sizeTYV.height / 2)
        contextTYV.rotate(by: -.pi / 6)
        for rowTYV in -2...4 {
            for columnTYV in -2...2 {
                let originTYV = CGPoint(
                    x: CGFloat(columnTYV) * (textSizeTYV.width + 80) - textSizeTYV.width / 2,
                    y: CGFloat(rowTYV) * (textSizeTYV.height + 120) - textSizeTYV.height / 2
                )
                (textTYV as NSString).draw(at: originTYV, withAttributes: attributesTYV)
            }
        }
        contextTYV.restoreGState()
    }

    // MARK: - 整页合成

    static func renderPageTYV(pageTYV: RecordTYVPage, includeOverlaysTYV: Bool = true) -> UIImage? {
        guard let sourceTYV = imageTYV(forTYVPage: pageTYV) else { return nil }
        let rotatedTYV = rotatedImageTYV(sourceTYV, degreesTYV: pageTYV.rotation)
        let croppedTYV = croppedImageTYV(rotatedTYV, quadTYV: pageTYV.cropPoints)
        let filteredTYV = filteredImageTYV(rotatedTYV, filterIDTYV: pageTYV.filterID, brightnessTYV: pageTYV.brightness, contrastTYV: pageTYV.contrast)
        let erasedTYV = applyingEraserTYV(filteredTYV, strokesTYV: pageTYV.eraseStrokes)
        return includeOverlaysTYV ? applyingOverlaysTYV(erasedTYV, overlaysTYV: pageTYV.overlays) : erasedTYV
    }

    /// 降采样到目标最长边像素（0 表示不降采样）。
    static func downsampledTYV(_ imageTYV: UIImage, maxPixelTYV: CGFloat) -> UIImage {
        guard maxPixelTYV > 0 else { return imageTYV }
        let widthTYV = max(imageTYV.size.width, 1)
        let heightTYV = max(imageTYV.size.height, 1)
        let longestTYV = max(widthTYV, heightTYV)
        guard longestTYV > maxPixelTYV else { return imageTYV }
        let ratioTYV = maxPixelTYV / longestTYV
        let targetTYV = CGSize(width: widthTYV * ratioTYV, height: heightTYV * ratioTYV)
        let formatTYV = UIGraphicsImageRendererFormat()
        formatTYV.scale = 1
        formatTYV.opaque = true
        return UIGraphicsImageRenderer(size: targetTYV, format: formatTYV).image { _ in
            imageTYV.draw(in: CGRect(origin: .zero, size: targetTYV))
        }
    }

    // MARK: - PDF

    static func makePDFTYV(pagesTYV: [RecordTYVPage], optionsTYV: PDFTYVOptions) -> Data? {
        let paperTYV = CatalogTYV.paperTYV(namedTYV: optionsTYV.paperNameTYV) ?? CatalogTYV.paperSizesTYV[3]
        let boundsTYV = CGRect(origin: .zero, size: paperTYV.pixelSizeTYV)
        let dataTYV = NSMutableData()
        var documentInfoTYV: [CFString: Any] = [
            kCGPDFContextCreator: "ToolsYedanVnqwy",
            kCGPDFContextTitle: "PDF扫描"
        ]
        if let passwordTYV = optionsTYV.passwordTYV, !passwordTYV.isEmpty {
            documentInfoTYV[kCGPDFContextUserPassword] = passwordTYV
            documentInfoTYV[kCGPDFContextOwnerPassword] = passwordTYV
        }
        UIGraphicsBeginPDFContextToData(dataTYV, boundsTYV, documentInfoTYV)
        defer { UIGraphicsEndPDFContext() }
        let mmToPointTYV = 72.0 / 25.4
        for (indexTYV, pageTYV) in pagesTYV.enumerated() {
            UIGraphicsBeginPDFPageWithInfo(boundsTYV, nil)
            guard let contextTYV = UIGraphicsGetCurrentContext() else { continue }
            contextTYV.saveGState()
            var marginsTYV = optionsTYV.marginsTYV
            if optionsTYV.pageModeTYV == PageModeTYV.facingPages.rawValue {
                if indexTYV % 2 == 0 {
                    marginsTYV.leftTYV = marginsTYV.rightTYV
                } else {
                    marginsTYV.rightTYV = marginsTYV.leftTYV
                }
            }
            let insetTYV = UIEdgeInsets(
                top: CGFloat(marginsTYV.topTYV) * mmToPointTYV,
                left: CGFloat(marginsTYV.leftTYV) * mmToPointTYV,
                bottom: CGFloat(marginsTYV.bottomTYV) * mmToPointTYV,
                right: CGFloat(marginsTYV.rightTYV) * mmToPointTYV
            )
            let contentTYV = boundsTYV.inset(by: insetTYV)
            UIColor.white.setFill()
            UIBezierPath(rect: boundsTYV).fill()
            guard let pageImageTYV = renderPageTYV(pageTYV: pageTYV, includeOverlaysTYV: true) else {
                contextTYV.restoreGState()
                continue
            }
            let downsampledTYV = downsampledTYV(pageImageTYV, maxPixelTYV: paperTYV.pixWidthTYV * optionsTYV.imageScaleTYV)
            let imageSizeTYV = downsampledTYV.size
            let scaleTYV = min(contentTYV.width / max(imageSizeTYV.width, 1), contentTYV.height / max(imageSizeTYV.height, 1))
            let drawSizeTYV = CGSize(width: imageSizeTYV.width * scaleTYV, height: imageSizeTYV.height * scaleTYV)
            let drawRectTYV = CGRect(
                x: contentTYV.midX - drawSizeTYV.width / 2,
                y: contentTYV.midY - drawSizeTYV.height / 2,
                width: drawSizeTYV.width,
                height: drawSizeTYV.height
            )
            downsampledTYV.draw(in: drawRectTYV)
            if optionsTYV.includePageNumbersTYV {
                drawPageNumberTYV(indexTYV: indexTYV, pageSizeTYV: boundsTYV.size,
                                  positionTYV: optionsTYV.pagePositionTYV,
                                  startPageTYV: optionsTYV.startPageTYV)
            }
            if !optionsTYV.watermarkTextTYV.isEmpty {
                drawWatermarkTYV(optionsTYV.watermarkTextTYV, inTYV: boundsTYV.size, colorTYV: UIColor.tyvHex("#2C2C2E"))
            }
            contextTYV.restoreGState()
        }
        return dataTYV as Data
    }

    static func drawPageNumberTYV(indexTYV: Int, pageSizeTYV: CGSize, positionTYV: Int, startPageTYV: Int) {
        let numberTYV = startPageTYV + indexTYV
        let titleTYV = "\(numberTYV)"
        let fontSizeTYV = pageSizeTYV.width / 75.0
        let positionIndexTYV = min(max(positionTYV, 0), 5)
        let xTYV = pageSizeTYV.width * PagePositionTYV.xRatiosTYV[positionIndexTYV] - fontSizeTYV * 0.25
        let yTYV = pageSizeTYV.height * PagePositionTYV.yRatiosTYV[positionIndexTYV] - fontSizeTYV * 0.5
        let attributesTYV: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: fontSizeTYV),
            .foregroundColor: UIColor.black
        ]
        (titleTYV as NSString).draw(at: CGPoint(x: xTYV, y: yTYV), withAttributes: attributesTYV)
    }

    static func writePDFTYV(_ dataTYV: Data, fileNameTYV: String) throws -> URL {
        let urlTYV = TYVLocations.exportDirectoryURL.appendingPathComponent(fileNameTYV)
        try dataTYV.write(to: urlTYV, options: .atomic)
        return urlTYV
    }

    static func writeImageTYV(_ imageTYV: UIImage, fileNameTYV: String, qualityTYV: CGFloat = 0.9) throws -> URL {
        guard let dataTYV = imageTYV.jpegData(compressionQuality: qualityTYV) else { throw AppTYVError.exportTYVFailed }
        let urlTYV = TYVLocations.exportDirectoryURL.appendingPathComponent(fileNameTYV)
        try dataTYV.write(to: urlTYV, options: .atomic)
        return urlTYV
    }

    // MARK: - OCR / 矩形检测

    static func recognizedTextTYV(inTYV imageTYV: UIImage, languageTYV: String) async throws -> String {
        guard let cgImageTYV = imageTYV.cgImage else { throw AppTYVError.imageTYVUnavailable }
        return try await withCheckedThrowingContinuation { continuationTYV in
            DispatchQueue.global(qos: .userInitiated).async {
                let requestTYV = VNRecognizeTextRequest()
                requestTYV.recognitionLevel = .accurate
                requestTYV.usesLanguageCorrection = true
                requestTYV.recognitionLanguages = [languageTYV, "zh-Hans", "en-US"]
                let handlerTYV = VNImageRequestHandler(cgImage: cgImageTYV, options: [:])
                do {
                    try handlerTYV.perform([requestTYV])
                    let observationsTYV = (requestTYV.results as? [VNRecognizedTextObservation]) ?? []
                    let textTYV = observationsTYV.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
                    continuationTYV.resume(returning: textTYV)
                } catch {
                    continuationTYV.resume(throwing: error)
                }
            }
        }
    }

    static func detectedQuadTYV(inTYV imageTYV: UIImage) async -> [RecordTYVPoint]? {
        guard let cgImageTYV = imageTYV.cgImage else { return nil }
        return await withCheckedContinuation { continuationTYV in
            DispatchQueue.global(qos: .userInitiated).async {
                let requestTYV = VNDetectRectanglesRequest()
                requestTYV.maximumObservations = 12
                requestTYV.minimumSize = 0.12
                requestTYV.minimumConfidence = 0.6
                requestTYV.quadratureTolerance = 30
                let handlerTYV = VNImageRequestHandler(cgImage: cgImageTYV, options: [:])
                do {
                    try handlerTYV.perform([requestTYV])
                    guard let observationTYV = (requestTYV.results as? [VNRectangleObservation])?.max(by: {
                        $0.boundingBox.width * $0.boundingBox.height < $1.boundingBox.width * $1.boundingBox.height
                    }), observationTYV.boundingBox.width * observationTYV.boundingBox.height > 0.12 else {
                        continuationTYV.resume(returning: nil)
                        return
                    }
                    let pointsTYV = [
                        RecordTYVPoint(x: observationTYV.topLeft.x, y: 1 - observationTYV.topLeft.y),
                        RecordTYVPoint(x: observationTYV.topRight.x, y: 1 - observationTYV.topRight.y),
                        RecordTYVPoint(x: observationTYV.bottomRight.x, y: 1 - observationTYV.bottomRight.y),
                        RecordTYVPoint(x: observationTYV.bottomLeft.x, y: 1 - observationTYV.bottomLeft.y)
                    ]
                    continuationTYV.resume(returning: pointsTYV)
                } catch {
                    continuationTYV.resume(returning: nil)
                }
            }
        }
    }
}

extension UIColor {
    static func tyvHex(_ hexTYV: String) -> UIColor {
        var stringTYV = hexTYV.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if stringTYV.hasPrefix("#") { stringTYV.removeFirst() }
        if stringTYV.count == 3 {
            stringTYV = stringTYV.map { "\($0)\($0)" }.joined()
        }
        guard stringTYV.count == 6, let valueTYV = UInt64(stringTYV, radix: 16) else { return .label }
        return UIColor(
            red: CGFloat((valueTYV >> 16) & 0xFF) / 255,
            green: CGFloat((valueTYV >> 8) & 0xFF) / 255,
            blue: CGFloat(valueTYV & 0xFF) / 255,
            alpha: 1
        )
    }
}
