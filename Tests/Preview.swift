import Foundation
import AppKit
import SwiftUI

@main struct Preview {
    @MainActor static func render(_ model: Controller, _ file: String, _ dark: Bool) throws {
        let view = NSHostingView(rootView: Panel(model:model).environment(\.colorScheme, dark ? .dark : .light))
        let window = NSWindow(contentRect:NSRect(x:0,y:0,width:348,height:500),styleMask:[.borderless],backing:.buffered,defer:false)
        window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        window.contentView = view
        let size = view.fittingSize
        window.setContentSize(size)
        view.frame = NSRect(origin:.zero,size:size)
        view.layoutSubtreeIfNeeded()
        window.displayIfNeeded()
        let image = view.bitmapImageRepForCachingDisplay(in:view.bounds)!
        view.cacheDisplay(in:view.bounds,to:image)
        let out = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:image.pixelsWide,pixelsHigh:image.pixelsHigh,bitsPerSample:8,
                 samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
        out.size = image.size
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:out)
        (dark ? NSColor(white:0.16,alpha:1) : NSColor(white:0.97,alpha:1)).setFill()
        NSBezierPath(roundedRect:view.bounds,xRadius:20,yRadius:20).fill()
        image.draw(in:view.bounds,from:NSRect(origin:.zero,size:image.size),operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
        NSGraphicsContext.restoreGraphicsState()
        try out.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"docs/screenshots/\(Languages.active)-\(file).png"))
        print(file, size)
    }
    @MainActor static func main() throws {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.prohibited)
        Languages.folder = URL(fileURLWithPath:"Resources")
        try FileManager.default.createDirectory(atPath:"docs/screenshots",withIntermediateDirectories:true)
        for code in Languages.supported {
        Languages.selection = code
        let model = Controller()
        model.sample.power.percent = 65
        model.sample.work = 3
        model.login = true
        model.reason = .work
        try render(model,"first",false)
        model.sample.ready = true; model.sample.present = true; model.lid = .held
        try render(model,"active",false)
        model.sample.phone = "Pixel 9"; model.minutes = 112; model.reason = .both
        try render(model,"phone",true)
        model.sample.work = 0; model.sample.phone = nil; model.minutes = 0
        model.reason = .idle; model.lid = .idle
        try render(model,"idle",true)
        model.enabled = false; model.reason = .off
        try render(model,"off",false)
        }
    }
}
