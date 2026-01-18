import SwiftUI

@main
struct TypeSmartApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        // 空的 WindowGroup,因为我们使用 NSStatusItem 和自定义窗口
        WindowGroup {
            EmptyView()
        }
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}
