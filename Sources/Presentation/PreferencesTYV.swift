// Architecture: FunctionalCoreShell
// Layer: Presentation / Preferences
import Foundation

enum PreferencesTYV {
    private static var defaultsTYV: UserDefaults { UserDefaults.standard }

    // 引导与条款
    static var hasCompletedOnboardingTYV: Bool {
        get { defaultsTYV.bool(forKey: "k_has_completed_onboarding") }
        set { defaultsTYV.set(newValue, forKey: "k_has_completed_onboarding") }
    }
    static var hasAcceptedTermsTYV: Bool {
        get { defaultsTYV.bool(forKey: "k_terms_accepted") }
        set { defaultsTYV.set(newValue, forKey: "k_terms_accepted") }
    }
    static func markOnboardingSkippedTYV() {
        defaultsTYV.set(true, forKey: "k_has_skipped_onboarding")
        defaultsTYV.set(true, forKey: "is_onboarding_skipped")
        defaultsTYV.set(true, forKey: "onboarding_skipped")
    }
    static var hasSkippedOnboardingTYV: Bool { defaultsTYV.bool(forKey: "k_has_skipped_onboarding") }

    // 搜索与排序
    static var searchCountTYV: Int {
        get { defaultsTYV.integer(forKey: "k_number_of_searches") }
        set { defaultsTYV.set(newValue, forKey: "k_number_of_searches") }
    }
    static var sortOptionRawTYV: Int {
        get { defaultsTYV.object(forKey: "sort_option") == nil ? 2 : defaultsTYV.integer(forKey: "sort_option") }
        set { defaultsTYV.set(newValue, forKey: "sort_option") }
    }

    // 扫描与 PDF 质量
    static var imageQualityTYV: Int {
        get { defaultsTYV.object(forKey: "imageQuality") == nil ? 70 : defaultsTYV.integer(forKey: "imageQuality") }
        set { defaultsTYV.set(newValue, forKey: "imageQuality") }
    }
    static var pdfQualityTYV: Int {
        get { defaultsTYV.object(forKey: "pdfQuality") == nil ? 90 : defaultsTYV.integer(forKey: "pdfQuality") }
        set { defaultsTYV.set(newValue, forKey: "pdfQuality") }
    }
    static var imageSizeIndexTYV: Int {
        get { defaultsTYV.integer(forKey: "imageSizeIndex") }
        set { defaultsTYV.set(newValue, forKey: "imageSizeIndex") }
    }
    static let imageSizeRatiosTYV: [Double] = [0.3, 0.5, 0.7, 1.0]
    static let imageSizePreviewSizesTYV: [(Int, Int)] = [(968, 1296), (1549, 2074), (1936, 2592), (2850, 4032)]
    static var imageSizeRatioTYV: Double {
        get {
            let indexTYV = min(max(imageSizeIndexTYV, 0), 3)
            return imageSizeRatiosTYV[indexTYV]
        }
        set {
            defaultsTYV.set(newValue, forKey: "image_quality_ratio")
            defaultsTYV.set(newValue, forKey: "imageQualityRatio")
        }
    }
    static var imageQualitySizeWidthTYV: Int {
        get { defaultsTYV.integer(forKey: "imageQualitySizeWidth") }
        set { defaultsTYV.set(newValue, forKey: "imageQualitySizeWidth") }
    }
    static var imageQualitySizeHeightTYV: Int {
        get { defaultsTYV.integer(forKey: "imageQualitySizeHeight") }
        set { defaultsTYV.set(newValue, forKey: "imageQualitySizeHeight") }
    }

    // PDF 设置
    static var paperNameTYV: String {
        get { defaultsTYV.string(forKey: "paper_size_name") ?? "A4" }
        set { defaultsTYV.set(newValue, forKey: "paper_size_name") }
    }
    static let defaultFileNameTemplateTYV = "[:tag].[:year].[:month].[:day].[:hour].[:minute].[:second]"
    static var fileNameTemplateTYV: String {
        get { defaultsTYV.string(forKey: "file_name_template") ?? defaultFileNameTemplateTYV }
        set { defaultsTYV.set(newValue, forKey: "file_name_template") }
    }
    static var lastDocumentNameTYV: String {
        get { defaultsTYV.string(forKey: "last_document_name") ?? "扫描文档" }
        set { defaultsTYV.set(newValue, forKey: "last_document_name") }
    }
    static func resolvedFileNameTYV(tagTYV: String, dateTYV: Date = Date()) -> String {
        let formatterTYV = DateFormatter()
        formatterTYV.dateFormat = "yyyy"
        let yearTYV = formatterTYV.string(from: dateTYV)
        formatterTYV.dateFormat = "MM"
        let monthTYV = formatterTYV.string(from: dateTYV)
        formatterTYV.dateFormat = "dd"
        let dayTYV = formatterTYV.string(from: dateTYV)
        formatterTYV.dateFormat = "HH"
        let hourTYV = formatterTYV.string(from: dateTYV)
        formatterTYV.dateFormat = "mm"
        let minuteTYV = formatterTYV.string(from: dateTYV)
        formatterTYV.dateFormat = "ss"
        let secondTYV = formatterTYV.string(from: dateTYV)
        var nameTYV = fileNameTemplateTYV
        nameTYV = nameTYV.replacingOccurrences(of: "[:tag]", with: tagTYV)
        nameTYV = nameTYV.replacingOccurrences(of: "[:year]", with: yearTYV)
        nameTYV = nameTYV.replacingOccurrences(of: "[:month]", with: monthTYV)
        nameTYV = nameTYV.replacingOccurrences(of: "[:day]", with: dayTYV)
        nameTYV = nameTYV.replacingOccurrences(of: "[:hour]", with: hourTYV)
        nameTYV = nameTYV.replacingOccurrences(of: "[:minute]", with: minuteTYV)
        nameTYV = nameTYV.replacingOccurrences(of: "[:second]", with: secondTYV)
        let invalidTYV = CharacterSet(charactersIn: "/\\:*?\"<>|")
        return nameTYV.components(separatedBy: invalidTYV).joined(separator: "-")
    }
    static var watermarkTextTYV: String {
        get { defaultsTYV.string(forKey: "watermark_text") ?? "" }
        set { defaultsTYV.set(newValue, forKey: "watermark_text") }
    }

    // 扫描设置
    static var autoScanEnabledTYV: Bool {
        get { defaultsTYV.bool(forKey: "isAutoScanEnabled") }
        set { defaultsTYV.set(newValue, forKey: "isAutoScanEnabled") }
    }
    static var autoScanThresholdTYV: Double {
        get { defaultsTYV.object(forKey: "autoScanThreshold") == nil ? 0.6 : defaultsTYV.double(forKey: "autoScanThreshold") }
        set { defaultsTYV.set(newValue, forKey: "autoScanThreshold") }
    }
    static var autoScanMatchingThresholdTYV: Double {
        get { defaultsTYV.object(forKey: "autoScanMatchingThreshold") == nil ? 0.5 : defaultsTYV.double(forKey: "autoScanMatchingThreshold") }
        set { defaultsTYV.set(newValue, forKey: "autoScanMatchingThreshold") }
    }
    static var autoScanPassCountTYV: Int {
        get { defaultsTYV.integer(forKey: "currentAutoScanPassCount") }
        set { defaultsTYV.set(newValue, forKey: "currentAutoScanPassCount") }
    }
    static var hasShownScanTutorialTYV: Bool {
        get { defaultsTYV.bool(forKey: "hasShownScanTutorial") }
        set { defaultsTYV.set(newValue, forKey: "hasShownScanTutorial") }
    }
    static var hasSeenEraserTutorialTYV: Bool {
        get { defaultsTYV.bool(forKey: "hasSeenEraserTutorial") }
        set { defaultsTYV.set(newValue, forKey: "hasSeenEraserTutorial") }
    }

    // 语言
    static var ocrLanguageTYV: String {
        get { defaultsTYV.string(forKey: "ocr_selected_language") ?? "zh-Hans" }
        set { defaultsTYV.set(newValue, forKey: "ocr_selected_language") }
    }
    static var appLanguageTYV: String {
        get { defaultsTYV.string(forKey: "app_language") ?? "zh-Hans" }
        set { defaultsTYV.set(newValue, forKey: "app_language") }
    }
    static var regionTYV: String {
        get { defaultsTYV.string(forKey: "app_region") ?? Locale.current.region?.identifier ?? "CN" }
        set { defaultsTYV.set(newValue, forKey: "app_region") }
    }

    // 额度计数
    static var ocrUsedCountTYV: Int {
        get { defaultsTYV.integer(forKey: "ocr_scans_used") }
        set { defaultsTYV.set(newValue, forKey: "ocr_scans_used") }
    }
    static var filterUsedCountTYV: Int {
        get { defaultsTYV.integer(forKey: "filter_uses_used") }
        set { defaultsTYV.set(newValue, forKey: "filter_uses_used") }
    }
    static var freeScansTotalTYV: Int {
        get { defaultsTYV.object(forKey: "free_scans_total") == nil ? 5 : defaultsTYV.integer(forKey: "free_scans_total") }
        set { defaultsTYV.set(newValue, forKey: "free_scans_total") }
    }
    static var freeScansUsedTYV: Int {
        get { defaultsTYV.integer(forKey: "free_scans_used") }
        set { defaultsTYV.set(newValue, forKey: "free_scans_used") }
    }
    static var freeScansLeftTYV: Int { max(0, freeScansTotalTYV - freeScansUsedTYV) }
    static var askAIUsedCountTYV: Int {
        get { defaultsTYV.integer(forKey: "ask_ai_used_count") }
        set { defaultsTYV.set(newValue, forKey: "ask_ai_used_count") }
    }
    static let askAIFreeLimitTYV = 20
    static var hasShownAIHintTYV: Bool {
        get { defaultsTYV.bool(forKey: "hasSeenAITooltipBeforeAppClose") }
        set { defaultsTYV.set(newValue, forKey: "hasSeenAITooltipBeforeAppClose") }
    }
    static var hasUsedAIByTooltipTYV: Bool {
        get { defaultsTYV.bool(forKey: "hasUseAIToolByTooltip") }
        set { defaultsTYV.set(newValue, forKey: "hasUseAIToolByTooltip") }
    }
    static var aiHintShownCountTYV: Int {
        get { defaultsTYV.integer(forKey: "showAskAIToolsTooltipCount") }
        set { defaultsTYV.set(newValue, forKey: "showAskAIToolsTooltipCount") }
    }

    // 其他
    static var hasRatedTYV: Bool {
        get { defaultsTYV.bool(forKey: "has_rated_app") }
        set { defaultsTYV.set(newValue, forKey: "has_rated_app") }
    }
    static var premiumBannerDismissedTYV: Bool {
        get { defaultsTYV.bool(forKey: "premium_banner_dismissed") }
        set { defaultsTYV.set(newValue, forKey: "premium_banner_dismissed") }
    }
    static var defaultFilterOriginalTYV: Bool {
        get { defaultsTYV.bool(forKey: "Default_Filter_B&W") }
        set { defaultsTYV.set(newValue, forKey: "Default_Filter_B&W") }
    }
    static var ocrResultAsHTMLTYV: Bool {
        get { defaultsTYV.bool(forKey: "ocr_result_as_html") }
        set { defaultsTYV.set(newValue, forKey: "ocr_result_as_html") }
    }
    static var imageQualityDisplayTYV: Int { imageQualityTYV }
    static var pdfQualityDisplayTYV: Int { pdfQualityTYV }
    static var freeQuotaLimitTYV: Int { 5 }
}
