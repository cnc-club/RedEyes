import Foundation
@main struct LocalizationChecks {
    static func main() throws {
        Languages.folder = URL(fileURLWithPath:"Resources")
        var reference = Set<String>()
        for code in Languages.supported {
            Languages.selection = code
            let data = try Data(contentsOf:Languages.resource("Localizable.strings"))
            let table = try PropertyListSerialization.propertyList(from:data,format:nil) as! [String:String]
            let keys = Set(table.keys)
            if reference.isEmpty { reference = keys }
            precondition(keys == reference && keys.count >= 67)
            precondition(table.allSatisfy { tr($0.key) == $0.value && !$0.value.isEmpty })
            precondition(sessionLabel(1).contains("1") && sessionLabel(3).contains("3"))
            precondition(tr("left").contains("%d"))
            let help = try String(contentsOf:Languages.resource("Instructions.txt"),encoding:.utf8)
            precondition(help.contains("RedEyes"))
            let readme = code == "en" ? "README.md" : "README.\(code).md"
            let page = try String(contentsOfFile:readme,encoding:.utf8)
            for state in ["active","phone"] {
                let path = "docs/screenshots/\(code)-\(state).png"
                precondition(page.contains(path) && FileManager.default.fileExists(atPath:path))
            }
            print("✓ \(code) — \(keys.count) interface strings, help, README and screenshots")
        }
    }
}
