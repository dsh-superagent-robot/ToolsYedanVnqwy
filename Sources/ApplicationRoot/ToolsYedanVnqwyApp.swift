// Architecture: FunctionalCoreShell
// Layer: Presentation / Application
import SwiftUI

@main
struct ToolsYedanVnqwyApp: App {
    @UIApplicationDelegateAdaptor(TYVAppDelegate.self) private var appDelegateTYV

    init() {
        TYVLaunchOptions.resetIfRequestedTYV()
    }

    var body: some Scene {
        WindowGroup {
            BootstrapTYVScreen()
        }
    }
}
