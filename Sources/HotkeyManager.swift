import Carbon
import AppKit

class HotkeyManager {
    var onKeyDown: (() -> Void)?
    var onKeyUp: (() -> Void)?
    
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var isKeyPressed = false
    
    init() {
        setupEventTap()
    }
    
    private func setupEventTap() {
        let eventMask = (1 << CGEventType.flagsChanged.rawValue)
        
        guard let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                guard let refcon = refcon else { return Unmanaged.passUnretained(event) }
                let manager = Unmanaged<HotkeyManager>.fromOpaque(refcon).takeUnretainedValue()
                return manager.handleEvent(proxy: proxy, type: type, event: event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            print("Failed to create event tap. Please grant Accessibility permissions.")
            return
        }
        
        self.eventTap = eventTap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)
    }
    
    private func handleEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .flagsChanged {
            let flags = event.flags
            
            // 检测 Fn 键 (.maskSecondaryFn)
            let isFnPressed = flags.contains(.maskSecondaryFn)
            
            // 确保没有按其他修饰键 (Command, Control, Option, Shift)
            // 注意: maskSecondaryFn 可能包含其他未使用的位，所以我们显式排除我们不想看到的键
            let otherModifiers: CGEventFlags = [.maskCommand, .maskControl, .maskAlternate, .maskShift]
            let hasOtherModifiers = !flags.intersection(otherModifiers).isEmpty
            
            // 按下: Fn 被按下且没有其他键
            if isFnPressed && !hasOtherModifiers && !isKeyPressed {
                isKeyPressed = true
                DispatchQueue.main.async {
                    self.onKeyDown?()
                }
            } 
            // 松开: Fn 不再被按下 (或者按下了其他键导致组合失效，这里简化为 Fn 松开)
            else if !isFnPressed && isKeyPressed {
                isKeyPressed = false
                DispatchQueue.main.async {
                    self.onKeyUp?()
                }
            }
        }
        
        return Unmanaged.passUnretained(event)
    }
    
    deinit {
        if let eventTap = eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
        }
        if let runLoopSource = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        }
    }
}
