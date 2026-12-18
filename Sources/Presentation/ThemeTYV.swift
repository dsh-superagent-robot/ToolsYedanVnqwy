// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import UIKit

extension Color {
    static let tyvPrimary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor.white : UIColor.tyvHex("#24ABFC")
    })
    static let tyvSecondary = Color(uiColor: UIColor.tyvHex("#3478F5"))
    static let tyvTextPrimary = Color(uiColor: UIColor.tyvHex("#2C2C2E"))
    static let tyvTextSecondary = Color(uiColor: UIColor.tyvHex("#4F6169"))
    static let tyvBarText = Color(uiColor: UIColor.tyvHex("#4B616B"))
    static let tyvPageBackground = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor.tyvHex("#000000") : UIColor.white
    })
    static let tyvMainBackground = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor.tyvHex("#121212") : UIColor.tyvHex("#EEEEEE")
    })
    static let tyvCellBackground = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor.tyvHex("#1C1C1E") : UIColor.tyvHex("#F2F2F7")
    })
    static let tyvGridBackground = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor.tyvHex("#121212") : UIColor.tyvHex("#E5E5E5")
    })
    static let tyvPopupBackground = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor.tyvHex("#17171A") : UIColor.tyvHex("#F5F5F5")
    })
    static let tyvBorder = Color(uiColor: UIColor.tyvHex("#ADADAD"))
    static let tyvSeparator = Color(uiColor: UIColor.tyvHex("#DEDFDF"))
    static let tyvSeparatorStrong = Color(uiColor: UIColor.tyvHex("#DDDCDD"))
    static let tyvArrow = Color(uiColor: UIColor.tyvHex("#97ABB2"))
    static let tyvSelectionBackground = Color(uiColor: UIColor.tyvHex("#EDF4FF"))
    static let tyvTagBackground = Color(uiColor: UIColor.tyvHex("#E6F6FF"))
    static let tyvError = Color(uiColor: UIColor.tyvHex("#FF453A"))
    static let tyvErrorBorder = Color(uiColor: UIColor.tyvHex("#FDE35A"))
    static let tyvCropBorder = Color(uiColor: UIColor.tyvHex("#24BAFC"))
    static let tyvIDBorder = Color(uiColor: UIColor.tyvHex("#B4ABFC"))
    static let tyvAskBackground = Color(uiColor: UIColor.tyvHex("#F9F9F9"))
    static let tyvDeleteBar = Color(uiColor: UIColor.tyvHex("#323236"))
    static let tyvPayTitle = Color(uiColor: UIColor.tyvHex("#18408B"))
    static let tyvSettingsHeader = Color(uiColor: UIColor.tyvHex("#3C3C43"))
    static let tyvCardStroke = Color(uiColor: UIColor.tyvHex("#ADADAD"))
    static let tyvCardFill = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor.tyvHex("#555858") : UIColor.white
    })
    static let tyvDarkOverlay = Color(uiColor: UIColor.tyvHex("#333333")).opacity(0.75)
    static let tyvMaskBlue = Color(uiColor: UIColor.tyvHex("#24ABFC")).opacity(0.5)
}

enum FontTYV {
    static func titleTYV(_ size: CGFloat = 28) -> Font { .system(size: size, weight: .bold) }
    static func emphasisTYV(_ size: CGFloat = 20) -> Font { .system(size: size, weight: .semibold) }
    static func bodyTYV(_ size: CGFloat = 15) -> Font { .system(size: size, weight: .regular) }
    static func captionTYV(_ size: CGFloat = 12) -> Font { .system(size: size, weight: .regular) }
}

struct TYVCardModifier: ViewModifier {
    var strokeTYV: Bool = true
    var cornerTYV: CGFloat = 14
    func body(content: Content) -> some View {
        content
            .background(RoundedRectangle(cornerRadius: cornerTYV, style: .continuous).fill(Color.tyvCardFill))
            .overlay(
                RoundedRectangle(cornerRadius: cornerTYV, style: .continuous)
                    .stroke(strokeTYV ? Color.tyvCardStroke : .clear, lineWidth: 1)
            )
    }
}

extension View {
    func tyvCard(strokeTYV: Bool = true, cornerTYV: CGFloat = 14) -> some View {
        modifier(TYVCardModifier(strokeTYV: strokeTYV, cornerTYV: cornerTYV))
    }
}

struct TYVPrimaryButtonStyle: ButtonStyle {
    var filledTYV: Bool = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(filledTYV ? Color.white : Color.tyvPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(filledTYV ? Color.tyvPrimary : Color.tyvPrimary.opacity(0.12))
            )
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct TYVToolButton: View {
    let iconTYV: String
    let titleTYV: String
    var enabledTYV: Bool = true
    var premiumTYV: Bool = false
    var actionTYV: () -> Void

    var body: some View {
        Button(action: actionTYV) {
            VStack(spacing: 6) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: iconTYV)
                        .font(.system(size: 21, weight: .regular))
                        .foregroundStyle(enabledTYV ? Color.tyvTextPrimary : Color.tyvArrow)
                        .frame(width: 38, height: 32)
                    if premiumTYV {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(Color.tyvPrimary)
                            .offset(x: 5, y: -3)
                    }
                }
                Text(titleTYV)
                    .font(.system(size: 11))
                    .foregroundStyle(enabledTYV ? Color.tyvBarText : Color.tyvArrow)
                    .lineLimit(1)
            }
            .frame(minWidth: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabledTYV)
    }
}

struct TYVEmptyView: View {
    let iconTYV: String
    let titleTYV: String
    let subtitleTYV: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: iconTYV)
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(Color.tyvArrow)
            Text(titleTYV).font(.system(size: 17, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
            Text(subtitleTYV).font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 42)
    }
}

struct TYVBusyOverlay: View {
    let titleTYV: String
    let subtitleTYV: String
    @State private var spinTYV = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.32).ignoresSafeArea()
            VStack(spacing: 14) {
                Circle()
                    .trim(from: 0.05, to: 0.8)
                    .stroke(Color.tyvPrimary, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 44, height: 44)
                    .rotationEffect(.degrees(spinTYV ? 360 : 0))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: spinTYV)
                Text(titleTYV).font(.system(size: 16, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                Text(subtitleTYV).font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
            }
            .padding(26)
            .frame(width: 230)
            .background(RoundedRectangle(cornerRadius: 18).fill(Color.tyvPageBackground))
            .onAppear { spinTYV = true }
        }
    }
}

struct TYVToastView: View {
    let messageTYV: String
    var body: some View {
        Text(messageTYV)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Capsule().fill(Color.black.opacity(0.78)))
            .padding(.bottom, 90)
    }
}

struct TYVSectionTitle: View {
    let titleTYV: String
    var body: some View {
        Text(titleTYV)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.tyvSettingsHeader)
            .textCase(.uppercase)
    }
}

struct TYVCloseButton: View {
    var actionTYV: () -> Void
    var body: some View {
        Button(action: actionTYV) {
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.tyvTextPrimary)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Color.tyvCellBackground))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("关闭")
    }
}

struct TYVCheckbox: View {
    let selectedTYV: Bool
    var body: some View {
        Image(systemName: selectedTYV ? "checkmark.circle.fill" : "circle")
            .font(.system(size: 20, weight: .regular))
            .foregroundStyle(selectedTYV ? Color.tyvPrimary : Color.tyvArrow)
    }
}

/// 统一的分页指示器：三页引导与内部轮播复用同一样式但含义由调用方声明。
struct TYVPageDots: View {
    let countTYV: Int
    let indexTYV: Int
    var body: some View {
        HStack(spacing: 7) {
            ForEach(0..<countTYV, id: \.self) { item in
                Capsule()
                    .fill(item == indexTYV ? Color.tyvPrimary : Color.tyvArrow.opacity(0.4))
                    .frame(width: item == indexTYV ? 22 : 7, height: 7)
                    .animation(.easeInOut(duration: 0.2), value: indexTYV)
            }
        }
        .accessibilityLabel("第 \(indexTYV + 1) 页，共 \(countTYV) 页")
    }
}

extension View {
    func tyvHideNavigationBar() -> some View {
        toolbar(.hidden, for: .navigationBar)
    }
}

struct TYVErrorBanner: View {
    let messageTYV: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Color.tyvError)
            Text(messageTYV).font(.system(size: 13)).foregroundStyle(Color.tyvError)
            Spacer()
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.tyvError.opacity(0.08)))
    }
}

struct TYVHidesTabBarModifier: ViewModifier {
    @EnvironmentObject private var actionsTYV: AppTYVActions

    func body(content: Content) -> some View {
        content
            .onAppear { actionsTYV.hidesTabBarTYV = true }
            .onDisappear { actionsTYV.hidesTabBarTYV = false }
    }
}

extension View {
    /// 二级及更深层页面统一隐藏底部 TabBar，返回后恢复。
    func tyvHidesTabBar() -> some View {
        modifier(TYVHidesTabBarModifier())
    }
}

struct TYVPaywallCoverModifier: ViewModifier {
    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions

    func body(content: Content) -> some View {
        content.fullScreenCover(item: $modelTYV.paywallRequestTYV) { requestTYV in
            PaywallTYVView(sourceTYV: requestTYV.sourceTYV, requestTYV: requestTYV)
                .environmentObject(modelTYV)
                .environmentObject(subscriptionTYV)
                .environmentObject(actionsTYV)
        }
    }
}

extension View {
    /// 全屏编辑器 / 工具页内部也要能承接订阅拦截，避免根视图被其覆盖时无法展示订阅页。
    func tyvPaywallCover() -> some View {
        modifier(TYVPaywallCoverModifier())
    }
}
