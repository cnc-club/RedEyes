import AppKit
import ServiceManagement
import SwiftUI

struct Sample: Equatable {
    var work = 0
    var sourceError = false
    var phone: String?
    var power = BatteryInfo()
    var ready = false
    var present = false
    var disabledExternally = false
}

/// All slow I/O is serialized off the menu's run loop. If the disk is briefly
/// locked or a USB function re-enumerates, don't drop an active session mid-turn.
private final class Sampler {
    private let reader = SessionReader()
    private var goodAt = -Double.infinity
    private var goodCount = 0
    private var phoneAt = -Double.infinity
    private var phone: String?

    func sample() -> Sample {
        let now = LidService.now
        var error = false
        do {
            goodCount = try reader.count()
            goodAt = now
        } catch {
            if now - goodAt >= 6 { goodCount = 0 }
        }
        error = now - goodAt >= 6
        if let name = Hardware.phone() {
            phoneAt = now
            phone = name
        } else if now - phoneAt >= 4 {
            phone = nil
        }
        let external = Hardware.rootValue("SleepDisabled") == true &&
            !FileManager.default.fileExists(atPath: LidService.marker)
        return Sample(work: goodCount, sourceError: error, phone: phone, power: Hardware.power(),
                      ready: Installer.ready, present: Installer.present, disabledExternally: external)
    }
}

enum SetupStatus: Equatable { case idle, installing, cancelled, failed }

final class Controller: ObservableObject {
    @Published var language = Languages.selection
    func setLanguage(_ code: String) {
        Languages.selection = code
        language = code
        defaults.set(code,forKey:"uiLanguage")
        updateIcon?()
    }
    @Published var enabled = true
    @Published var android = true
    @Published var login = false
    @Published var loginBlocked = false
    @Published var sample = Sample()
    @Published var reason: GuardReason = .idle
    @Published var lid: LidResult = .idle
    @Published var setup: SetupStatus = .idle
    @Published var minutes = 0
    @Published var idleFailed = false
    var updateIcon: (() -> Void)?
    var hidePanel: (() -> Void)?
    var showPanel: (() -> Void)?

    private let defaults = UserDefaults.standard
    private let blocker = IdleBlocker()
    private let display = DisplayManager()
    private let client = LidClient()
    private let sampler = Sampler()
    private let queue = DispatchQueue(label: "local.dozor.sample", qos: .utility)
    private var timer: DispatchSourceTimer?
    private var timerEnd: Double?
    private var inFlight = false
    private var running = false
    private var activity: NSObjectProtocol?

    var issue: Bool { !sample.ready || lid == .unavailable || lid == .failure }
    var protectingLid: Bool { reason.active && (lid == .held || lid == .external) }
    var external: Bool { sample.disabledExternally || lid == .external }

    func start() {
        defaults.register(defaults: ["enabled": true, "android": true])
        enabled = defaults.bool(forKey: "enabled")
        android = defaults.bool(forKey: "android")
        running = true
        client.changed = { [weak self] in self?.reflect() }
        if !defaults.bool(forKey: "loginOffered") {
            setLogin(true)
            defaults.set(true, forKey: "loginOffered")
        } else { refreshLogin() }
        let t = DispatchSource.makeTimerSource(queue: .main)
        t.schedule(deadline: .now(), repeating: .milliseconds(1500), leeway: .milliseconds(130))
        t.setEventHandler { [weak self] in self?.refresh() }
        t.resume()
        timer = t
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(refresh), name: NSWorkspace.didWakeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(refresh), name: ProcessInfo.thermalStateDidChangeNotification, object: nil)
    }

    func stop() {
        running = false
        timer?.cancel()
        timer = nil
        client.disconnect()
        blocker.release()
        if let activity { ProcessInfo.processInfo.endActivity(activity); self.activity = nil }
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        NotificationCenter.default.removeObserver(self)
    }

    @objc func refresh() {
        guard running, !inFlight else { return }
        inFlight = true
        queue.async { [sampler, weak self] in
            let next = sampler.sample()
            DispatchQueue.main.async {
                guard let self, self.running else { return }
                self.inFlight = false
                if self.sample != next { self.sample = next }
                self.evaluate()
            }
        }
    }

    private func reflect() {
        if lid != client.result { lid = client.result }
        updateIcon?()
    }

    private func evaluate() {
        guard running else { return }
        let left = max(0, Int(ceil(((timerEnd ?? 0) - LidService.now) / 60)))
        if left == 0 { timerEnd = nil }
        if minutes != left { minutes = left }
        let next = GuardReason.choose(enabled: enabled, sessions: sample.work, phoneEnabled: android,
                                      detected: sample.phone != nil, timed: left > 0, battery: sample.power)
        if reason != next { reason = next }
        let active = next.active
        if active && activity == nil {
            activity = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep,
                         reason: tr("activity"))
        } else if !active, let activity {
            ProcessInfo.processInfo.endActivity(activity)
            self.activity = nil
        }
        let success = blocker.apply(active)
        display.update(active:active)
        let failed = active && !success
        if failed != idleFailed { idleFailed = failed }
        client.drive(active && sample.ready && setup != .installing)
        reflect()
    }

    func setEnabled(_ on: Bool) {
        enabled = on
        defaults.set(on, forKey: "enabled")
        if !on { timerEnd = nil }
        evaluate()
        if on { refresh() }
    }

    func setAndroid(_ on: Bool) {
        android = on
        defaults.set(on, forKey: "android")
        if !on { timerEnd = nil }
        evaluate()
    }

    func charge(_ count: Int) {
        if count > 0 && !android { setAndroid(true) }
        timerEnd = count > 0 ? LidService.now + Double(count) * 60 : nil
        evaluate()
    }

    func refreshLogin() {
        login = SMAppService.mainApp.status == .enabled
        loginBlocked = SMAppService.mainApp.status == .requiresApproval
    }

    func setLogin(_ on: Bool) {
        do {
            if on {
                if SMAppService.mainApp.status == .requiresApproval {
                    SMAppService.openSystemSettingsLoginItems()
                } else if SMAppService.mainApp.status != .enabled { try SMAppService.mainApp.register() }
            } else { try SMAppService.mainApp.unregister() }
            refreshLogin()
        } catch {
            refreshLogin()
            loginBlocked = true
        }
    }

    func configure(remove: Bool = false) {
        guard setup != .installing else { return }
        setup = .installing
        client.disconnect()
        hidePanel?()
        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            guard let self, self.running else { return }
            do {
                try Installer.change(remove: remove)
                self.setup = .idle
            } catch Installer.Problem.cancelled {
                self.setup = .cancelled
            } catch {
                self.setup = .failed
            }
            self.sample.ready = Installer.ready
            self.sample.present = Installer.present
            self.evaluate()
            self.refresh()
            self.showPanel?()
        }
    }
}
