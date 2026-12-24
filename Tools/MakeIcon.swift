import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

@main struct MakeIcon {
    static func main() throws {
        let dir = URL(fileURLWithPath: CommandLine.arguments[1])
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let source = CGImageSourceCreateWithURL(URL(fileURLWithPath:"Resources/Owl.png") as CFURL,nil)!
        let logo = CGImageSourceCreateImageAtIndex(source,0,nil)!
        for point in [16,32,128,256,512] {
            for scale in [1,2] {
                let n = point*scale
                let c = CGContext(data:nil, width:n, height:n, bitsPerComponent:8, bytesPerRow:n*4,
                     space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
                c.translateBy(x:0,y:CGFloat(n))
                c.scaleBy(x:CGFloat(n)/1024,y:-CGFloat(n)/1024)
                Owl.icon(c,image:logo)
                let name = "icon_\(point)x\(point)" + (scale == 2 ? "@2x" : "") + ".png"
                let dest = CGImageDestinationCreateWithURL(dir.appendingPathComponent(name) as CFURL,UTType.png.identifier as CFString,1,nil)!
                CGImageDestinationAddImage(dest,c.makeImage()!,nil)
                precondition(CGImageDestinationFinalize(dest))
            }
        }
    }
}
