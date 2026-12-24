import Foundation

enum LidService {
    static let name = "local.dozor.lid"
    static let binary = "/Library/PrivilegedHelperTools/" + name
    static let plist = "/Library/LaunchDaemons/" + name + ".plist"
    static let marker = "/private/var/db/" + name + ".held"
    static let ttl: TimeInterval = 25
    static var now: TimeInterval { Double(clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)) / 1_000_000_000 }
}

@objc(DozorLidProtocol) protocol LidProtocol {
    func request(_ keepAwake: Bool, withReply reply: @escaping (Int) -> Void)
}

enum LidResult: Int {
    case idle, held, external, failure, unavailable
}
