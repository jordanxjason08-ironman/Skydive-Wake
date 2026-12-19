import AppKit
import Foundation
let root=URL(fileURLWithPath:CommandLine.arguments[1]);try FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
for size in [16,32,128,256,512] {for scale in [1,2] {
    let side=size*scale;let image=NSImage(size:NSSize(width:side,height:side));image.lockFocus()
    let n=CGFloat(side);NSColor(calibratedRed:33/255,green:95/255,blue:72/255,alpha:1).setFill()
    NSBezierPath(roundedRect:NSRect(x:n*0.06,y:n*0.06,width:n*0.88,height:n*0.88),xRadius:n*0.19,yRadius:n*0.19).fill()
    NSColor.white.setFill()
    for (i,height) in [0.23,0.43,0.57,0.34].enumerated(){let h=n*height;NSBezierPath(roundedRect:NSRect(x:n*(0.24+Double(i)*0.135),y:(n-h)/2,width:n*0.075,height:h),xRadius:n*0.0375,yRadius:n*0.0375).fill()}
    image.unlockFocus();let rep=NSBitmapImageRep(data:image.tiffRepresentation!)!
    let suffix=scale==2 ? "@2x":"";try rep.representation(using:.png,properties:[:])!.write(to:root.appendingPathComponent("icon_\(size)x\(size)\(suffix).png"))
}}
