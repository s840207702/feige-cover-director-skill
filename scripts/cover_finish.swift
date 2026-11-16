// 封面定稿的本地像素处理。
// scan   <图> x0,y0,x1,y1                       在深色背景的区域内测出图标包围盒
// patch  <图> <图标> x0,y0,x1,y1 <输出> [x,y,r]   按包围盒换真实图标，可选局部减泛红
// resize <放大图> <图标> <原宽> x0,y0,x1,y1 <输出>  缩到原尺寸 2 倍并重新贴清晰图标
// 坐标都按原图左上角为原点。
import Foundation
import CoreGraphics
import CoreImage
import ImageIO
import UniformTypeIdentifiers

let cs = CGColorSpace(name: CGColorSpace.sRGB)!
func fail(_ m: String) -> Never { FileHandle.standardError.write((m + "\n").data(using: .utf8)!); exit(2) }
func load(_ p: String) -> CGImage {
  guard let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: p) as CFURL, nil), let i = CGImageSourceCreateImageAtIndex(s, 0, nil) else { fail("读不了图片：\(p)") }
  return i
}
func nums(_ s: String) -> [CGFloat] { s.split(separator: ",").map { CGFloat(Double($0) ?? 0) } }
func save(_ c: CGContext, _ p: String) {
  let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: p) as CFURL, UTType.png.identifier as CFString, 1, nil)!
  CGImageDestinationAddImage(d, c.makeImage()!, nil)
  if !CGImageDestinationFinalize(d) { fail("写不了：\(p)") }
}
func canvas(_ w: Int, _ h: Int) -> CGContext {
  CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
}
func pixel(_ c: CGContext, _ x: Int, _ y: Int) -> (UInt8, UInt8, UInt8) {
  let d = c.data!.bindMemory(to: UInt8.self, capacity: c.height * c.bytesPerRow), p = y * c.bytesPerRow + x * 4
  return (d[p], d[p+1], d[p+2])
}
func square(_ b: [CGFloat], scale: CGFloat) -> (cx: CGFloat, cy: CGFloat, size: CGFloat) {
  let w = b[2]-b[0]+1, h = b[3]-b[1]+1
  return ((b[0]+b[2]+1)/2*scale, (b[1]+b[3]+1)/2*scale, max(w, h)*scale)
}
func drawIcon(_ c: CGContext, _ icon: CGImage, cx: CGFloat, cy: CGFloat, size: CGFloat, erase: Bool) {
  let H = CGFloat(c.height), r = CGRect(x: cx-size/2, y: H-cy-size/2, width: size, height: size), rad = size*0.2237
  if erase {
    // 用图标左侧的背景色盖掉模型画的白边
    let sx = max(0, Int(cx-size/2)-8), sy = min(c.height-1, Int(cy)), v = pixel(c, sx, sy)
    c.setFillColor(CGColor(colorSpace: cs, components: [CGFloat(v.0)/255, CGFloat(v.1)/255, CGFloat(v.2)/255, 1])!)
    let e = size*0.03
    c.addPath(CGPath(roundedRect: r.insetBy(dx: -e, dy: -e), cornerWidth: rad+e, cornerHeight: rad+e, transform: nil)); c.fillPath()
  }
  c.saveGState(); c.addPath(CGPath(roundedRect: r, cornerWidth: rad, cornerHeight: rad, transform: nil)); c.clip()
  c.interpolationQuality = .high; c.draw(icon, in: r); c.restoreGState()
}

let a = CommandLine.arguments
guard a.count >= 2 else { fail("子命令：scan / patch / resize") }
switch a[1] {
case "scan":
  guard a.count == 4 else { fail("scan <图> x0,y0,x1,y1") }
  let img = load(a[2]), box = nums(a[3]).map { Int($0) }
  let c = canvas(img.width, img.height); c.draw(img, in: CGRect(x:0,y:0,width:img.width,height:img.height))
  var x0 = img.width, y0 = img.height, x1 = 0, y1 = 0
  for y in box[1]..<min(box[3], img.height) { for x in box[0]..<min(box[2], img.width) {
    let v = pixel(c, x, y)
    if max(v.0, v.1, v.2) > 90 { x0 = min(x0,x); x1 = max(x1,x); y0 = min(y0,y); y1 = max(y1,y) }
  }}
  print("\(x0),\(y0),\(x1),\(y1)")
case "patch":
  guard a.count >= 6 else { fail("patch <图> <图标> x0,y0,x1,y1 <输出> [x,y,r]") }
  let img = load(a[2]), icon = load(a[3]), b = nums(a[4])
  let w = CGFloat(img.width), h = CGFloat(img.height), rect = CGRect(x:0,y:0,width:w,height:h)
  var src = img
  if a.count >= 7 {
    let s = nums(a[6]), base = CIImage(cgImage: img)
    let cc = CIFilter(name: "CIColorControls")!
    cc.setValue(base, forKey: kCIInputImageKey); cc.setValue(0.87, forKey: kCIInputSaturationKey); cc.setValue(0.004, forKey: kCIInputBrightnessKey)
    let rg = CIFilter(name: "CIRadialGradient")!
    rg.setValue(CIVector(x: s[0], y: h-s[1]), forKey: "inputCenter"); rg.setValue(s[2]*0.2, forKey: "inputRadius0"); rg.setValue(s[2], forKey: "inputRadius1")
    rg.setValue(CIColor.white, forKey: "inputColor0"); rg.setValue(CIColor.black, forKey: "inputColor1")
    let bl = CIFilter(name: "CIBlendWithMask")!
    bl.setValue(cc.outputImage!, forKey: kCIInputImageKey); bl.setValue(base, forKey: kCIInputBackgroundImageKey); bl.setValue(rg.outputImage!.cropped(to: rect), forKey: "inputMaskImage")
    src = CIContext().createCGImage(bl.outputImage!, from: rect, format: .RGBA8, colorSpace: cs)!
  }
  let c = canvas(img.width, img.height); c.draw(src, in: rect)
  let q = square(b, scale: 1); drawIcon(c, icon, cx: q.cx, cy: q.cy, size: q.size, erase: true)
  save(c, a[5])
case "resize":
  guard a.count == 7 else { fail("resize <放大图> <图标> <原宽> x0,y0,x1,y1 <输出>") }
  let img = load(a[2]), icon = load(a[3]), ow = Int(a[4])!, b = nums(a[5])
  let W = ow*2, H = Int(CGFloat(W) * CGFloat(img.height) / CGFloat(img.width))
  let c = canvas(W, H); c.interpolationQuality = .high; c.draw(img, in: CGRect(x:0,y:0,width:W,height:H))
  let q = square(b, scale: 2); drawIcon(c, icon, cx: q.cx, cy: q.cy, size: q.size, erase: false)
  save(c, a[6])
default: fail("未知子命令：\(a[1])")
}
