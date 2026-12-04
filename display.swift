// Lists the main display's modes; with "set", switches to the largest HiDPI (2x) mode, so captures are Retina sharp.
import CoreGraphics
import Foundation
let d = CGMainDisplayID()
let opts = [kCGDisplayShowDuplicateLowResolutionModes: kCFBooleanTrue] as CFDictionary
let modes = (CGDisplayCopyAllDisplayModes(d, opts) as? [CGDisplayMode]) ?? []
for m in modes { print("\(m.width)x\(m.height) pixels \(m.pixelWidth)x\(m.pixelHeight) \(m.refreshRate)Hz usable=\(m.isUsableForDesktopGUI())") }
if CommandLine.arguments.count > 1 && CommandLine.arguments[1] == "set" {
  let hidpi = modes.filter { $0.pixelWidth == 2 * $0.width && $0.isUsableForDesktopGUI() && $0.width >= 1200 }.sorted { $0.width > $1.width }
  guard let best = hidpi.first else { print("no HiDPI mode"); exit(0) }
  var cfg: CGDisplayConfigRef?
  CGBeginDisplayConfiguration(&cfg)
  CGConfigureDisplayWithDisplayMode(cfg, d, best, nil)
  let r = CGCompleteDisplayConfiguration(cfg, .permanently)
  print("set \(best.width)x\(best.height) (\(best.pixelWidth)x\(best.pixelHeight)) result \(r.rawValue)")
}
