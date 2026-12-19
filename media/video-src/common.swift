import AppKit

let W:CGFloat=1920
let H:CGFloat=1080
let ink=NSColor(srgbRed:24/255,green:50/255,blue:43/255,alpha:1)
let accent=NSColor(srgbRed:33/255,green:95/255,blue:72/255,alpha:1)
let muted=NSColor(srgbRed:84/255,green:105/255,blue:94/255,alpha:1)
let paper=NSColor(srgbRed:243/255,green:245/255,blue:242/255,alpha:1)
let root=URL(fileURLWithPath:FileManager.default.currentDirectoryPath)
func rect(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat)->NSRect{NSRect(x:x,y:H-y-h,width:w,height:h)}
func text(_ s:String,_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ size:CGFloat,_ weight:NSFont.Weight = .regular,_ color:NSColor = ink){
    let p=NSMutableParagraphStyle();p.lineBreakMode = .byWordWrapping;p.lineSpacing=5
    let a:NSAttributedString=NSAttributedString(string:s,attributes:[.font:NSFont.systemFont(ofSize:size,weight:weight),.foregroundColor:color,.paragraphStyle:p])
    a.draw(in:rect(x,y,w,h))
}
func box(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ color:NSColor,_ radius:CGFloat=0){color.setFill();NSBezierPath(roundedRect:rect(x,y,w,h),xRadius:radius,yRadius:radius).fill()}
func image(_ path:String,_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ cropHeader:Bool=false){
    guard let img=NSImage(contentsOfFile:root.appendingPathComponent(path).path) else{fatalError("Missing image: "+path)}
    guard let original=img.cgImage(forProposedRect:nil,context:nil,hints:nil) else{fatalError("Invalid image")}
    let skip=cropHeader ? 44:0
    let source=original.cropping(to:CGRect(x:0,y:skip,width:original.width,height:original.height-skip))!
    NSGraphicsContext.current!.cgContext.draw(source,in:rect(x,y,w,h))
}
func footer(){text("界面截图与操作示意 / UI screenshots + illustrated workflow",96,1008,1730,40,21,.regular,muted)}
func render(_ name:String,_ draw:()->Void){
    guard let bitmap=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:Int(W),pixelsHigh:Int(H),bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0),let ctx=NSGraphicsContext(bitmapImageRep:bitmap) else{fatalError("Cannot allocate frame")}
    NSGraphicsContext.saveGraphicsState();NSGraphicsContext.current=ctx
    box(0,0,W,H,paper);draw();footer();ctx.flushGraphics();NSGraphicsContext.restoreGraphicsState()
    let url=root.appendingPathComponent("build/launch-video/"+name+".png")
    try! FileManager.default.createDirectory(at:url.deletingLastPathComponent(),withIntermediateDirectories:true)
    try! bitmap.representation(using:.png,properties:[:])!.write(to:url)
    print(url.path)
}
