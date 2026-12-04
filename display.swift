// Displays and their modes. "list": every online display with its modes. "retina <id>": switch that display to its
// largest 2x mode. "main <id>": make that display the main one (origin 0,0, the others to its right).
import CoreGraphics
import Foundation
let args = CommandLine.arguments
var ids = [CGDirectDisplayID](repeating: 0, count: 16); var n: UInt32 = 0
CGGetOnlineDisplayList(16, &ids, &n)
let online = Array(ids.prefix(Int(n)))
let opts = [kCGDisplayShowDuplicateLowResolutionModes: kCFBooleanTrue] as CFDictionary
func modes(_ d: CGDirectDisplayID) -> [CGDisplayMode] { (CGDisplayCopyAllDisplayModes(d, opts) as? [CGDisplayMode]) ?? [] }
switch args.count > 1 ? args[1] : "list" {
case "retina":
  let d = CGDirectDisplayID(args[2])!
  guard let best = modes(d).filter({ $0.pixelWidth == 2 * $0.width && $0.isUsableForDesktopGUI() }).sorted(by: { $0.width > $1.width }).first else { print("no 2x mode on \(d)"); break }
  var cfg: CGDisplayConfigRef?; CGBeginDisplayConfiguration(&cfg)
  CGConfigureDisplayWithDisplayMode(cfg, d, best, nil)
  print("retina \(d): \(best.width)x\(best.height) (\(best.pixelWidth)x\(best.pixelHeight)) -> \(CGCompleteDisplayConfiguration(cfg, .forSession).rawValue)")
case "main":
  let d = CGDirectDisplayID(args[2])!
  var cfg: CGDisplayConfigRef?; CGBeginDisplayConfiguration(&cfg)
  CGConfigureDisplayOrigin(cfg, d, 0, 0)
  var x = Int32(CGDisplayBounds(d).width)
  for o in online where o != d { CGConfigureDisplayOrigin(cfg, o, x, 0); x += Int32(CGDisplayBounds(o).width) }
  print("main \(d) -> \(CGCompleteDisplayConfiguration(cfg, .forSession).rawValue)")
default:
  for d in online {
    let cur = CGDisplayCopyDisplayMode(d)
    print("display \(d) main=\(CGDisplayIsMain(d) != 0) bounds=\(CGDisplayBounds(d)) current=\(cur.map { "\($0.width)x\($0.height) px \($0.pixelWidth)x\($0.pixelHeight)" } ?? "?")")
    for m in modes(d) { print("  \(m.width)x\(m.height) px \(m.pixelWidth)x\(m.pixelHeight) usable=\(m.isUsableForDesktopGUI())") }
  }
}
