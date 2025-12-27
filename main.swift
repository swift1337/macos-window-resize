import Cocoa
import ApplicationServices

func printUsage() {
    print("Usage: resize [w|width|h|height] [pixels]")
    print("Examples:")
    print("  resize w -20    # Decrease width by 20px")
    print("  resize width 50 # Increase width by 50px")
    print("  resize h -30    # Decrease height by 30px")
}

func checkAccessibilityPermissions() -> Bool {
    let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
    let trusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
    return trusted
}

func getFocusedWindow(verbose: Bool = false) -> AXUIElement? {
    // Use NSWorkspace to get the frontmost application
    guard let frontmostApp = NSWorkspace.shared.frontmostApplication else {
        if verbose { print("Debug: Could not get frontmost application from NSWorkspace") }
        return nil
    }

    let pid = frontmostApp.processIdentifier
    if verbose {
        print("Debug: Frontmost app: \(frontmostApp.localizedName ?? "unknown") (PID: \(pid))")
    }

    // Create AXUIElement for the application
    let app = AXUIElementCreateApplication(pid)

    // Try main window first (most reliable for frontmost window)
    var mainWindow: CFTypeRef?
    let mainResult = AXUIElementCopyAttributeValue(app, kAXMainWindowAttribute as CFString, &mainWindow)
    if verbose {
        print("Debug: kAXMainWindowAttribute result: \(mainResult.rawValue)")
    }
    if mainResult == .success, let window = mainWindow {
        return (window as! AXUIElement)
    }

    // Fallback: try focused window
    var focusedWindow: CFTypeRef?
    let windowResult = AXUIElementCopyAttributeValue(app, kAXFocusedWindowAttribute as CFString, &focusedWindow)
    if verbose {
        print("Debug: kAXFocusedWindowAttribute result: \(windowResult.rawValue)")
    }
    if windowResult == .success, let window = focusedWindow {
        return (window as! AXUIElement)
    }

    // Last resort: try getting first window from windows array
    var windowsValue: CFTypeRef?
    let windowsResult = AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &windowsValue)
    if verbose {
        print("Debug: kAXWindowsAttribute result: \(windowsResult.rawValue)")
    }
    if windowsResult == .success, let windows = windowsValue as? [AXUIElement], !windows.isEmpty {
        return windows[0]
    }

    return nil
}

func getWindowFrame(_ window: AXUIElement) -> (position: CGPoint, size: CGSize)? {
    var positionValue: CFTypeRef?
    var sizeValue: CFTypeRef?

    guard AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &positionValue) == .success,
          AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &sizeValue) == .success else {
        return nil
    }

    var position = CGPoint.zero
    var size = CGSize.zero

    AXValueGetValue(positionValue as! AXValue, .cgPoint, &position)
    AXValueGetValue(sizeValue as! AXValue, .cgSize, &size)

    return (position, size)
}

func resizeWindow(_ window: AXUIElement, dimension: String, delta: CGFloat) -> Bool {
    guard let frame = getWindowFrame(window) else {
        print("Error: Could not get window frame")
        return false
    }

    var newPosition = frame.position
    var newSize = frame.size

    switch dimension {
    case "w", "width":
        newSize.width += delta
        // Adjust position to keep window relatively centered
        newPosition.x -= delta / 2

    case "h", "height":
        newSize.height += delta
        // Adjust position to keep window relatively centered
        newPosition.y -= delta / 2

    default:
        return false
    }

    // Ensure minimum size
    newSize.width = max(newSize.width, 100)
    newSize.height = max(newSize.height, 100)

    // Set new position and size
    let newPositionValue = AXValueCreate(.cgPoint, &newPosition)!
    let newSizeValue = AXValueCreate(.cgSize, &newSize)!

    let posResult = AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, newPositionValue)
    let sizeResult = AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, newSizeValue)

    if posResult != .success || sizeResult != .success {
        print("Error: Could not set window attributes")
        return false
    }

    return true
}

func main() {
    let args = CommandLine.arguments

    var verbose = false
    var dimension = ""
    var delta = 0.0

    // Check for verbose flag
    if args.contains("-v") || args.contains("--verbose") {
        verbose = true
    }

    // Filter out flags (but keep negative numbers)
    let nonFlagArgs = args.filter { arg in
        if arg == "-v" || arg == "--verbose" {
            return false
        }
        return true
    }

    guard nonFlagArgs.count == 3 else {
        printUsage()
        exit(1)
    }

    dimension = nonFlagArgs[1].lowercased()
    guard let parsedDelta = Double(nonFlagArgs[2]) else {
        print("Error: Invalid pixel value '\(nonFlagArgs[2])'")
        printUsage()
        exit(1)
    }
    delta = parsedDelta

    guard dimension == "w" || dimension == "width" || dimension == "h" || dimension == "height" else {
        print("Error: Invalid dimension '\(nonFlagArgs[1])'")
        printUsage()
        exit(1)
    }

    if !checkAccessibilityPermissions() {
        print("Error: Accessibility permissions required")
        print("Please grant accessibility permissions in System Preferences > Security & Privacy > Privacy > Accessibility")
        exit(1)
    }

    guard let window = getFocusedWindow(verbose: verbose) else {
        print("Error: Could not get focused window")
        exit(1)
    }

    if resizeWindow(window, dimension: dimension, delta: CGFloat(delta)) {
        print("Window resized successfully")
        exit(0)
    } else {
        print("Error: Failed to resize window")
        exit(1)
    }
}

main()
