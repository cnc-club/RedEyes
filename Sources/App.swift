import AppKit
import SwiftUI
import ServiceManagement
import Combine

final class MenuDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private var item: NSStatusItem!
    private var popover: NSPopover!
    private var host: NSHostingController<Panel>!
    private var sizing: AnyCancellable?
    private let controller = Controller()
    private var iconKey = ""
    private var window: NSWindow?
    private var windowHost: NSHostingController<Panel>?
    private var oldLanguage = "?"


    func applicationDidFinishLaunching(_ note: Notification) {
        if let other = NSRunningApplication.runningApplications(withBundleIdentifier: "local.dozor.app")
                .first(where: { $0.processIdentifier != getpid() && !$0.isTerminated }) {
            other.activate(options: [])
            NSApp.terminate(nil)
            return
        }
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.target = self
        item.button?.action = #selector(toggle)
        item.button?.setAccessibilityLabel(Brand.name)
        host = NSHostingController(rootView: Panel(model:controller))
        host.sizingOptions = [.preferredContentSize]
        popover = NSPopover()
        popover.delegate = self
        popover.contentViewController = host
        popover.behavior = .transient
        popover.animates = false
        controller.updateIcon = { [weak self] in self?.update() }
        controller.hidePanel = { [weak self] in self?.popover.performClose(nil) }
        controller.showPanel = { [weak self] in self?.showWindow() }
        sizing = controller.objectWillChange.sink { [weak self] in
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                if self.popover.isShown { self.popover.contentSize = self.host.view.fittingSize }
                if let window = self.window, let content = self.windowHost, window.isVisible {
                    window.setContentSize(content.view.fittingSize)
                }
            }
        }
        update()
        controller.start()
        let args = CommandLine.arguments
        if args.contains("--migrate-login") {
            if SMAppService.mainApp.status == .enabled { try? SMAppService.mainApp.unregister() }
            controller.setLogin(true)
        }
        if args.contains("--configure") && !Installer.ready {
            DispatchQueue.main.asyncAfter(deadline:.now()+0.8) { self.controller.configure() }
        } else if !UserDefaults.standard.bool(forKey:"introduced") || args.contains("--show") {
            DispatchQueue.main.asyncAfter(deadline:.now()+0.6) { self.showWindow() }
        }
        UserDefaults.standard.set(true, forKey:"introduced")
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if popover != nil { showWindow() }
        return true
    }

    func applicationWillTerminate(_ note: Notification) {
        controller.stop()
        if item != nil { NSStatusBar.system.removeStatusItem(item) }
    }

    func popoverDidClose(_ notification: Notification) {
        item.button?.highlight(false)
    }

    @objc private func toggle() {
        if popover.isShown { popover.performClose(nil) } else { show() }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    @objc private func showWindow() {
        if popover.isShown { popover.performClose(nil) }
        controller.refreshLogin()
        controller.refresh()
        NSApp.activate(ignoringOtherApps:true)
        if window == nil {
            let content = NSHostingController(rootView:Panel(model:controller))
            content.sizingOptions = [.preferredContentSize]
            let w = NSWindow(contentViewController:content)
            w.styleMask = [.titled,.closable,.miniaturizable]
            w.isReleasedWhenClosed = false
            w.title = Brand.name
            w.titleVisibility = .hidden
            w.titlebarAppearsTransparent = true
            w.setContentSize(content.view.fittingSize)
            w.center()
            windowHost = content
            window = w
        }
        if let content = windowHost { window?.setContentSize(content.view.fittingSize) }
        window?.deminiaturize(nil)
        window?.makeKeyAndOrderFront(nil)
    }

    private func updateMenu() {
        guard oldLanguage != Languages.active else { return }
        oldLanguage = Languages.active
        let bar = NSMenu(), root = NSMenuItem(), menu = NSMenu()
        bar.addItem(root)
        menu.addItem(withTitle: tr("showApp"),action:#selector(showWindow),keyEquivalent:"1").target = self
        menu.addItem(withTitle: tr("closeWindow"),action:#selector(NSWindow.performClose(_:)),keyEquivalent:"w")
        menu.addItem(.separator())
        menu.addItem(withTitle: tr("quit") + " RedEyes",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
        root.submenu = menu
        NSApp.mainMenu = bar
    }

    private func show() {
        guard let anchor = item.button else { return }
        controller.refreshLogin()
        controller.refresh()
        NSApp.activate(ignoringOtherApps:true)
        popover.contentSize = host.view.fittingSize
        if !popover.isShown { popover.show(relativeTo:anchor.bounds,of:anchor,preferredEdge:.minY) }
        popover.contentViewController?.view.window?.makeKey()
        anchor.highlight(true)
    }

    private func update() {
        updateMenu()
        let active = controller.reason.active
        let warning = controller.enabled && (controller.issue || controller.idleFailed || controller.sample.sourceError)
        let off = !controller.enabled
        let key = "\(active) \(warning) \(off)"
        let working = controller.protectingLid ? tr("safeLid") : tr("keepOpen")
        let suffix = off ? tr("off") : (active ? working : tr("waiting"))
        let hint = "\(Brand.name) · \(suffix) · Codex — \(controller.sample.work)"
        if item.button?.toolTip != hint { item.button?.toolTip = hint }
        guard iconKey != key else { return }
        iconKey = key
        let image = NSImage(size:NSSize(width:20,height:18),flipped:true) { _ in
            guard let c = NSGraphicsContext.current?.cgContext else { return false }
            Owl.status(c,awake:active,warning:warning,off:off)
            return true
        }
        image.isTemplate = true
        item.button?.image = image
    }
}

@main struct RedEyesApp {
    @MainActor static func main() {
        if CommandLine.arguments.contains("--check-link") {
            let connection = NSXPCConnection(serviceName:"local.dozor.app.PowerLink")
            connection.remoteObjectInterface = NSXPCInterface(with:LidProtocol.self)
            connection.setCodeSigningRequirement("cdhash H\"\(linkCDHash)\"")
            connection.resume()
            let ended = DispatchSemaphore(value:0)
            let proxy = connection.remoteObjectProxyWithErrorHandler { error in
                print(error.localizedDescription); exit(2)
            } as! LidProtocol
            proxy.request(false) { result in
                if result == LidResult.idle.rawValue { ended.signal() }
            }
            guard ended.wait(timeout:.now()+5) == .success else { exit(3) }
            connection.invalidate()
            print("PowerLink OK")
            return
        }
        if CommandLine.arguments.contains("--diagnose") {
            let count = try? SessionReader().count()
            let b = Hardware.power()
            print("active=\(count ?? -1) android=\(Hardware.phone() != nil) power=\(b.plugged) battery=\(b.percent ?? -1)")
            print("service=\(Installer.ready) login=\(SMAppService.mainApp.status.rawValue) disabled=\(Hardware.rootValue("SleepDisabled") == true) closed=\(Hardware.rootValue("AppleClamshellState") == true)")
            return
        }
        let app = NSApplication.shared
        let delegate = MenuDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        withExtendedLifetime(delegate) { app.run() }
    }
}
