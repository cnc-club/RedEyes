import CoreGraphics
import Foundation
import ImageIO

// Resolution-independent artwork. All drawing coordinates use a top-left origin.
enum Owl {
    static func color(_ n: Int, _ a: CGFloat = 1) -> CGColor {
        CGColor(red: CGFloat(n >> 16 & 255) / 255, green: CGFloat(n >> 8 & 255) / 255,
                blue: CGFloat(n & 255) / 255, alpha: a)
    }

    private static func gradient(_ c: CGContext, _ a: Int, _ b: Int, _ size: CGSize) {
        let ramp = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: [color(a),color(b)] as CFArray, locations: [0,1])!
        c.drawLinearGradient(ramp, start: .zero, end: CGPoint(x: size.width * 0.72, y: size.height), options: [.drawsAfterEndLocation])
    }

    private static func oval(_ c: CGContext, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ fill: CGColor) {
        c.setFillColor(fill)
        c.fillEllipse(in: CGRect(x: x-r, y:y-r, width:r*2, height:r*2))
    }

    static func sky(_ c: CGContext, size: CGSize, awake: Bool, accent: Bool = true) {
        let w = size.width, h = size.height
        gradient(c, 0x111631, accent ? (awake ? 0x743e31 : 0x373761) : 0x384055, size)
        for i in 0...46 {
            let x = CGFloat((i * 71 + 14) % 271) / 271 * w
            let y = CGFloat((i * 107 + 8) % 239) / 239 * h
            if x < w*0.55 && y > 12 && y < h-22 { continue }
            oval(c, x, y, i % 4 == 0 ? 0.95 : 0.55, color(0xdfefff, i % 3 == 0 ? 0.8 : 0.43))
        }
        for j in 0...2 {
            let base = h * (0.78 + CGFloat(j)*0.09)
            c.beginPath()
            c.move(to: CGPoint(x:0, y:h))
            c.addLine(to: CGPoint(x:0, y:base+10))
            for i in 0...8 {
                let x = CGFloat(i)*w/8
                let dy = cos(CGFloat(i)*1.8+CGFloat(j)*3) * (j == 2 ? h*0.048 : h*0.10)
                c.addLine(to: CGPoint(x:x,y:base+dy))
            }
            c.addLine(to: CGPoint(x:w,y:h))
            c.closePath()
            c.setFillColor(color(0x0d1531, 0.23 + CGFloat(j)*0.1))
            c.fillPath()
        }
        let x = w-104, y: CGFloat = 23
        c.beginPath()
        c.move(to: CGPoint(x:x+1,y:y-8))
        c.addCurve(to: CGPoint(x:x+8,y:y+2), control1: CGPoint(x:x-3,y:y-2),control2: CGPoint(x:x+2,y:y+4))
        c.addCurve(to: CGPoint(x:x+1,y:y-8),control1: CGPoint(x:x+3,y:y+14),control2: CGPoint(x:x-16,y:y-5))
        c.setFillColor(color(0xffde97)); c.fillPath()
        for (dx,dy,r) in [(20.0,18.0,3.0),(93.0,48.0,2.1),(123.0,35.0,2.1)] {
            star(c, w-dx, dy, r)
        }
    }

    static func star(_ c: CGContext, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
        c.beginPath()
        for i in 0...7 {
            let theta = CGFloat(i) * .pi / 4
            let d = i % 2 == 0 ? r : r * 0.28
            let p = CGPoint(x:x+cos(theta)*d, y:y+sin(theta)*d)
            if i == 0 { c.move(to:p) } else { c.addLine(to:p) }
        }
        c.closePath()
        c.setFillColor(color(0xffe3a6)); c.fillPath()
    }

    static func icon(_ c: CGContext, image: CGImage) {
        c.saveGState()
        let rect = CGRect(x:94,y:94,width:836,height:836)
        let p = CGPath(roundedRect:rect,cornerWidth:194,cornerHeight:194,transform:nil)
        c.setShadow(offset:CGSize(width:0,height:-14),blur:32,color:color(0x0b122c,0.26))
        c.addPath(p); c.setFillColor(color(0x192642)); c.fillPath()
        c.restoreGState()
        c.saveGState()
        c.addPath(p); c.clip()
        gradient(c,0x10152e,0x694130,CGSize(width:1024,height:1024))
        star(c,201,466,31); star(c,806,202,29); star(c,486,176,20)
        star(c,268,779,15); star(c,835,684,21); star(c,327,196,13)
        c.addPath(p); c.setStrokeColor(color(0xffffff,0.19)); c.setLineWidth(10); c.strokePath()
        c.restoreGState()
        c.translateBy(x:0,y:1024)
        c.scaleBy(x:1,y:-1)
        c.interpolationQuality = .high
        c.draw(image,in:CGRect(x:141,y:139,width:742,height:742))
    }

    static func status(_ c: CGContext, awake: Bool, warning: Bool, off: Bool) {
        c.saveGState()
        defer { c.restoreGState() }
        c.setFillColor(CGColor(gray:0,alpha:1))
        c.move(to:CGPoint(x:1,y:1)); c.addLine(to:CGPoint(x:6,y:3))
        c.addQuadCurve(to:CGPoint(x:14,y:3),control:CGPoint(x:10,y:1.6))
        c.addLine(to:CGPoint(x:19,y:1)); c.addLine(to:CGPoint(x:18.6,y:7))
        c.addCurve(to:CGPoint(x:1.4,y:7),control1:CGPoint(x:21.7,y:20),control2:CGPoint(x:-1.7,y:20))
        c.closePath(); c.fillPath()
        c.setBlendMode(.clear)
        for x: CGFloat in [6.1,13.9] {
            if awake {
                c.fillEllipse(in:CGRect(x:x-3.25,y:5.25,width:6.5,height:6.5))
            } else {
                c.setLineWidth(1.6); c.setLineCap(.round)
                c.move(to:CGPoint(x:x-2.3,y:8.2)); c.addQuadCurve(to:CGPoint(x:x+2.3,y:8.2),control:CGPoint(x:x,y:11.7)); c.strokePath()
            }
        }
        c.move(to:CGPoint(x:8.5,y:11.8)); c.addLine(to:CGPoint(x:11.5,y:11.8))
        c.addLine(to:CGPoint(x:10,y:14)); c.closePath(); c.fillPath()
        c.setBlendMode(.normal)
        if awake { for x: CGFloat in [6.1,13.9] { c.fillEllipse(in:CGRect(x:x-1.55,y:6.95,width:3.1,height:3.1)) } }
        if off {
            for (mode,width) in [(CGBlendMode.clear,3.5),(CGBlendMode.normal,1.55)] {
                c.setBlendMode(mode); c.setLineWidth(width)
                c.move(to:CGPoint(x:2,y:1)); c.addLine(to:CGPoint(x:18,y:17)); c.strokePath()
            }
        } else if warning {
            c.setBlendMode(.clear); c.fillEllipse(in:CGRect(x:13,y:10.3,width:8,height:8))
            c.setBlendMode(.normal); c.fillEllipse(in:CGRect(x:14.5,y:11.8,width:5,height:5))
        }
    }
}
