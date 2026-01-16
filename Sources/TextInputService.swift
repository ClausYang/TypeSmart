import AppKit
import Carbon

class TextInputService {
    static let shared = TextInputService()
    
    func pasteText(_ text: String) async {
        await MainActor.run {
            // 保存当前剪贴板内容
            let pasteboard = NSPasteboard.general
            let oldContents = pasteboard.string(forType: .string)
            
            // 复制新文本
            pasteboard.clearContents()
            pasteboard.setString(text, forType: .string)
            
            // 等待一小段时间确保剪贴板更新
            Thread.sleep(forTimeInterval: 0.1)
            
            // 模拟 Cmd+V
            let source = CGEventSource(stateID: .hidSystemState)
            
            // V 键的 keyCode 是 9
            let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true)
            keyDown?.flags = .maskCommand
            
            let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false)
            keyUp?.flags = .maskCommand
            
            keyDown?.post(tap: .cghidEventTap)
            Thread.sleep(forTimeInterval: 0.05)
            keyUp?.post(tap: .cghidEventTap)
            
            // 恢复剪贴板 (可选)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if let oldContents = oldContents {
                    pasteboard.clearContents()
                    pasteboard.setString(oldContents, forType: .string)
                }
            }
        }
    }
}
