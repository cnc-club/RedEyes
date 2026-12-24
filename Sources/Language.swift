import Foundation

enum Languages {
    static let supported = ["en","ru","zh-Hans","es","pt"]
    static let names = ["English", "Русский", "简体中文", "Español", "Português"]
    static var folder = Bundle.main.resourceURL!
    static var selection = UserDefaults.standard.string(forKey:"uiLanguage") ?? ""
    static var active: String {
        if supported.contains(selection) { return selection }
        for s in Locale.preferredLanguages {
            let short = String(s.prefix(2))
            if short == "zh" { return "zh-Hans" }
            if supported.contains(short) { return short }
        }
        return "en"
    }
    static private var tables: [String:[String:String]] = [:]
    static func resource(_ name: String) -> URL {
        folder.appendingPathComponent(active + ".lproj").appendingPathComponent(name)
    }
    static func text(_ key: String) -> String {
        let lang = active
        if tables[lang] == nil,
           let data = try? Data(contentsOf:resource("Localizable.strings")),
           let map = try? PropertyListSerialization.propertyList(from:data,format:nil) as? [String:String] {
            tables[lang] = map
        }
        return tables[lang]?[key] ?? key
    }
}

func tr(_ key: String) -> String { Languages.text(key) }

func sessionLabel(_ count: Int) -> String {
    if Languages.active == "ru" { return pluralSessions(count) }
    return tr(count == 1 ? "sessionOne" : "sessionMany").replacingOccurrences(of:"%d",with:String(count))
}
