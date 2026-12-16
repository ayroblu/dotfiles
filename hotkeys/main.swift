import AppKit
import Carbon.HIToolbox

let terminalApps = ["alacritty", "Alacritty", "kitty", "Ghostty"]
let smallScreenApps = ["Slack"]
let maximizedApps = ["Chrome", "Safari"]
let windowSubroles = [kAXStandardWindowSubrole, kAXDialogSubrole, kAXSystemDialogSubrole]
var actions: [() -> Void] = []

bind(kVK_ANSI_0, cmdKey | optionKey | controlKey, layoutWindows)
for key in [kVK_ANSI_0, kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3] {
    bind(key, controlKey | optionKey) { dragFocusedWindowToSpace(key) }
}
bind(kVK_ANSI_E, cmdKey | optionKey | controlKey | shiftKey, centerMouseInFocusedWindow)
bind(kVK_F17, shiftKey | optionKey | controlKey, centerMouseInFocusedWindow)

var hotKeyPressed = EventTypeSpec(
    eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
InstallEventHandler(
    GetApplicationEventTarget(),
    { _, event, _ in
        var id = EventHotKeyID()
        GetEventParameter(
            event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil,
            MemoryLayout<EventHotKeyID>.size, nil, &id)
        actions[Int(id.id)]()
        return noErr
    }, 1, &hotKeyPressed, nil, nil)

AXIsProcessTrustedWithOptions(
    [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary)
NSApplication.shared.setActivationPolicy(.accessory)
NSApplication.shared.run()

func bind(_ key: Int, _ modifiers: Int, _ action: @escaping () -> Void) {
    var ref: EventHotKeyRef?
    RegisterEventHotKey(
        UInt32(key), UInt32(modifiers), EventHotKeyID(signature: 0, id: UInt32(actions.count)),
        GetApplicationEventTarget(), 0, &ref)
    actions.append(action)
}

func layoutWindows() {
    let screens = NSScreen.screens
    let primary = screens[0]
    let smallest = screens.min { area($0.visibleFrame) < area($1.visibleFrame) }!
    let other = screens.count > 2 ? screens.first { $0 != primary && $0 != smallest }! : primary
    for app in NSWorkspace.shared.runningApplications
    where app.activationPolicy == .regular && !app.isHidden {
        let name = app.localizedName ?? ""
        let element = AXUIElementCreateApplication(app.processIdentifier)
        for window in attribute(element, kAXWindowsAttribute) as? [AXUIElement] ?? [] {
            guard windowSubroles.contains(attribute(window, kAXSubroleAttribute) as? String ?? ""),
                attribute(window, kAXMinimizedAttribute) as? Bool != true,
                attribute(window, "AXFullScreen") as? Bool != true
            else { continue }
            if terminalApps.contains(where: { name.contains($0) }) {
                setFrame(window, visibleFrame(primary))
            } else if smallScreenApps.contains(where: { name.contains($0) }) {
                if screens.count > 1 { setFrame(window, visibleFrame(smallest)) }
            } else if maximizedApps.contains(where: { name.contains($0) }) {
                setFrame(window, visibleFrame(other))
            } else {
                moveToScreen(window, other)
            }
        }
    }
}

func dragFocusedWindowToSpace(_ key: Int) {
    guard let window = focusedWindow() else { return }
    let frame = windowFrame(window)
    let grab = CGPoint(x: frame.minX + 50, y: frame.minY + 5)
    let original = CGEvent(source: nil)!.location
    CGWarpMouseCursorPosition(grab)
    usleep(10_000)
    postMouse(.leftMouseDown, grab)
    usleep(10_000)
    for keyDown in [true, false] {
        let event = CGEvent(keyboardEventSource: nil, virtualKey: CGKeyCode(key), keyDown: keyDown)!
        event.flags = .maskControl
        event.post(tap: .cgSessionEventTap)
    }
    usleep(10_000)
    postMouse(.leftMouseUp, grab)
    usleep(10_000)
    CGWarpMouseCursorPosition(original)
}

func centerMouseInFocusedWindow() {
    guard let window = focusedWindow() else { return }
    let frame = windowFrame(window)
    CGWarpMouseCursorPosition(CGPoint(x: frame.midX, y: frame.midY))
}

func area(_ rect: CGRect) -> CGFloat {
    rect.width * rect.height
}

func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
    var value: CFTypeRef?
    AXUIElementCopyAttributeValue(element, name as CFString, &value)
    return value
}

func setFrame(_ window: AXUIElement, _ frame: CGRect) {
    var origin = frame.origin
    var size = frame.size
    let position = AXValueCreate(.cgPoint, &origin)!
    let dimensions = AXValueCreate(.cgSize, &size)!
    AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, dimensions)
    AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, position)
    AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, dimensions)
}

func visibleFrame(_ screen: NSScreen) -> CGRect {
    var frame = screen.visibleFrame
    frame.origin.y = NSScreen.screens[0].frame.maxY - frame.maxY
    return frame
}

func moveToScreen(_ window: AXUIElement, _ screen: NSScreen) {
    let frame = windowFrame(window)
    let from = NSScreen.screens.map(visibleFrame).max {
        area($0.intersection(frame)) < area($1.intersection(frame))
    }!
    let to = visibleFrame(screen)
    if from == to { return }
    let scaleX = to.width / from.width
    let scaleY = to.height / from.height
    setFrame(
        window,
        CGRect(
            x: to.minX + (frame.minX - from.minX) * scaleX,
            y: to.minY + (frame.minY - from.minY) * scaleY,
            width: frame.width * scaleX,
            height: frame.height * scaleY))
}

func windowFrame(_ window: AXUIElement) -> CGRect {
    var frame = CGRect.zero
    if let position = attribute(window, kAXPositionAttribute) {
        AXValueGetValue(position as! AXValue, .cgPoint, &frame.origin)
    }
    if let size = attribute(window, kAXSizeAttribute) {
        AXValueGetValue(size as! AXValue, .cgSize, &frame.size)
    }
    return frame
}

func focusedWindow() -> AXUIElement? {
    guard let app = NSWorkspace.shared.frontmostApplication else { return nil }
    let element = AXUIElementCreateApplication(app.processIdentifier)
    return attribute(element, kAXFocusedWindowAttribute).map { $0 as! AXUIElement }
}

func postMouse(_ type: CGEventType, _ point: CGPoint) {
    CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: point, mouseButton: .left)!
        .post(tap: .cgSessionEventTap)
}
