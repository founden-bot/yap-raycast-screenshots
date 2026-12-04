// Small UI driver for the capture run. trusted | tree <app> | press <app> <title> | frame <app> <title> |
// click <x> <y> | mouse <x> <y> | type <text> | key <return|escape|down|up|cmdk|cmda>
import Cocoa
import ApplicationServices
let a = CommandLine.arguments
func axApp(_ name: String) -> AXUIElement? {
  NSWorkspace.shared.runningApplications.first { $0.localizedName == name }.map { AXUIElementCreateApplication($0.processIdentifier) }
}
func attr(_ e: AXUIElement, _ k: String) -> AnyObject? { var v: AnyObject?; return AXUIElementCopyAttributeValue(e, k as CFString, &v) == .success ? v : nil }
func label(_ e: AXUIElement) -> String {
  for k in [kAXTitleAttribute, kAXDescriptionAttribute, kAXValueAttribute, kAXIdentifierAttribute] as [String] { if let s = attr(e, k) as? String, !s.isEmpty { return s } }
  return ""
}
func frame(_ e: AXUIElement) -> CGRect {
  var p = CGPoint.zero, s = CGSize.zero
  if let v = attr(e, kAXPositionAttribute) { AXValueGetValue(v as! AXValue, .cgPoint, &p) }
  if let v = attr(e, kAXSizeAttribute) { AXValueGetValue(v as! AXValue, .cgSize, &s) }
  return CGRect(origin: p, size: s)
}
func walk(_ e: AXUIElement, _ depth: Int, _ f: (AXUIElement, Int) -> Bool) -> Bool {
  if f(e, depth) { return true }
  if depth > 30 { return false }
  for c in (attr(e, kAXChildrenAttribute) as? [AXUIElement]) ?? [] { if walk(c, depth + 1, f) { return true } }
  for c in (attr(e, kAXWindowsAttribute) as? [AXUIElement]) ?? [] where depth == 0 { if walk(c, depth + 1, f) { return true } }
  return false
}
func find(_ app: String, _ title: String) -> AXUIElement? {
  guard let root = axApp(app) else { return nil }
  var hit: AXUIElement?
  _ = walk(root, 0) { e, _ in
    if label(e) == title, let r = attr(e, kAXRoleAttribute) as? String, ["AXButton", "AXMenuItem", "AXRadioButton", "AXCell", "AXStaticText"].contains(r) { hit = e; return true }
    return false
  }
  return hit
}
func post(_ e: CGEvent?) { e?.post(tap: .cghidEventTap); usleep(30000) }
func key(_ code: CGKeyCode, _ flags: CGEventFlags = []) {
  let down = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: true); down?.flags = flags; post(down)
  let up = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: false); up?.flags = flags; post(up)
}
func click(_ p: CGPoint) {
  post(CGEvent(mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: p, mouseButton: .left))
  post(CGEvent(mouseEventSource: nil, mouseType: .leftMouseDown, mouseCursorPosition: p, mouseButton: .left))
  post(CGEvent(mouseEventSource: nil, mouseType: .leftMouseUp, mouseCursorPosition: p, mouseButton: .left))
}
switch a.count > 1 ? a[1] : "" {
case "trusted": print("AXIsProcessTrusted \(AXIsProcessTrusted())")
case "tree":
  guard let root = axApp(a[2]) else { print("no app \(a[2])"); break }
  _ = walk(root, 0) { e, d in
    print(String(repeating: "  ", count: d) + "\((attr(e, kAXRoleAttribute) as? String) ?? "?") \"\(label(e))\" \(frame(e))"); return false }
case "press":
  guard let e = find(a[2], a[3]) else { print("not found: \(a[3])"); break }
  let r = AXUIElementPerformAction(e, kAXPressAction as CFString)
  print("press \(a[3]) -> \(r.rawValue) at \(frame(e))")
case "frame":
  guard let e = find(a[2], a[3]) else { print("not found: \(a[3])"); break }
  let f = frame(e); print("\(Int(f.midX)) \(Int(f.midY))")
case "click": click(CGPoint(x: Double(a[2])!, y: Double(a[3])!)); print("clicked \(a[2]),\(a[3])")
case "mouse": CGWarpMouseCursorPosition(CGPoint(x: Double(a[2])!, y: Double(a[3])!)); print("mouse \(a[2]),\(a[3])")
case "type":
  for ch in a[2] {
    let s = Array(String(ch).utf16)
    let d = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: true); d?.keyboardSetUnicodeString(stringLength: s.count, unicodeString: s); post(d)
    let u = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: false); u?.keyboardSetUnicodeString(stringLength: s.count, unicodeString: s); post(u)
  }
  print("typed \(a[2])")
case "key":
  switch a[2] {
  case "return": key(36); case "escape": key(53); case "down": key(125); case "up": key(126)
  case "cmdk": key(40, .maskCommand); case "cmda": key(0, .maskCommand); case "delete": key(51)
  default: print("unknown key")
  }
  print("key \(a[2])")
default: print("usage")
}
