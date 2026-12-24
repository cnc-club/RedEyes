import SwiftUI
import ServiceManagement

enum Brand {
    static let name = "RedEyes"
    static let accent = Color(red:0.69,green:0.31,blue:0.22)
}

struct Panel: View {
    @ObservedObject var model: Controller
    private let inset: CGFloat = 16
    @Environment(\.colorScheme) private var scheme
    private static let owl = NSImage(contentsOf:Languages.folder.appendingPathComponent("Owl.png"))

    private func batteryIcon(_ charge: Int) -> String {
        if model.sample.power.plugged { return "bolt.fill" }
        return "battery.\(min(4,max(0,(charge+12)/25))*25)percent"
    }

    private var headline: (String, String) {
        if model.external { return (tr("external"),tr("externalDetail")) }
        switch model.reason {
        case .off: return (tr("offTitle"),tr("canSleep"))
        case .idle: return (tr("waiting"),tr("canSleep"))
        case .hot: return (tr("pause"),tr("overheat"))
        case .lowBattery: return (tr("pause"),tr("low"))
        default:
            if model.idleFailed && model.lid != .held { return (tr("noGuard"),tr("failedSleep")) }
            if model.issue { return (tr("working"),tr("keepOpen")) }
            if !model.protectingLid { return (tr("checking"),tr("connecting")) }
            return (tr("awake"),tr("safeLid"))
        }
    }

    private var hero: some View {
        ZStack(alignment:.leading) {
            Canvas { ctx, size in
                ctx.withCGContext { c in
                    Owl.sky(c, size:size, awake:model.reason.active, accent:model.enabled)

                }
            }
            if let picture = Self.owl {
                Image(nsImage:picture).resizable().scaledToFit()
                    .frame(width:76,height:76).opacity(model.enabled ? 1 : 0.55)
                    .frame(maxWidth:.infinity,alignment:.trailing).padding(.trailing,10)
                    .accessibilityHidden(true)
            }
            VStack(alignment:.leading,spacing:5) {
                Text(headline.0).font(.system(size:19,weight:.bold,design:.rounded))
                Text(headline.1).font(.system(size:12,weight:.medium)).opacity(0.88)
            }
            .foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.85)
            .padding(.leading,16).padding(.trailing,90)
        }
        .frame(height:90)
        .clipShape(RoundedRectangle(cornerRadius:16,style:.continuous))
        .accessibilityElement(children:.combine)
    }

    private func symbol(_ name: String,_ color: Color) -> some View {
        Image(systemName:name)
            .font(.system(size:15,weight:.medium))
            .foregroundStyle(color)
            .frame(width:32,height:32)
            .background(color.opacity(0.13),in:RoundedRectangle(cornerRadius:10,style:.continuous))
            .accessibilityHidden(true)
    }

    private func toggle(_ title: String,_ value: Bool,_ change: @escaping (Bool)->Void) -> some View {
        Toggle(title,isOn:Binding(get: { value }, set:change))
            .labelsHidden().toggleStyle(DashboardSwitch())
            .accessibilityLabel(title).accessibilityValue(value ? tr("on") : tr("off"))
    }

    private var tasks: some View {
        HStack(spacing:11) {
            symbol("terminal",.indigo)
            VStack(alignment:.leading,spacing:3) {
                Text(tr("sessions")).fontWeight(.medium)
                if model.sample.sourceError { Text(tr("cannotRead")).font(.caption).foregroundStyle(.orange) }
                else { Text(tr("noScheduled")).font(.caption).foregroundStyle(.secondary) }
            }
            Spacer(minLength:4)
            let count = model.sample.work
            Text(model.sample.sourceError ? "—" : count == 0 ? tr("none") : sessionLabel(count))
                .font(.system(size:12,weight:.medium)).monospacedDigit()
                .foregroundStyle(count > 0 && model.enabled ? Color.primary : Color.secondary)
                .lineLimit(1).minimumScaleFactor(0.85)
        }.help(tr("sessionsHelp"))
    }

    private var timer: some View {
        HStack(spacing:8) {
            if model.minutes > 0 {
                Label(tr("left").replacingOccurrences(of:"%d",with:String(model.minutes)),systemImage:"timer")
                    .font(.system(size:12,weight:.medium)).monospacedDigit()
                Spacer()
                Button(tr("stop")) { model.charge(0) }
                    .controlSize(.small)
            } else {
                Menu {
                    Text(tr("prevent"))
                    Button(tr("half")) { model.charge(30) }
                    Button(tr("one")) { model.charge(60) }
                    Button(tr("two")) { model.charge(120) }
                    Button(tr("four")) { model.charge(240) }
                } label: {
                    HStack(spacing:5) { Image(systemName:"timer"); Text(tr("timer")); Image(systemName:"chevron.down").font(.system(size:9,weight:.semibold)) }
                    .font(.system(size:12,weight:.medium))
                }
                .menuStyle(.borderlessButton).menuIndicator(.visible).fixedSize()
                .help(tr("timerHelp"))
                Spacer()
            }
        }.foregroundStyle(scheme == .dark ? Color(red:1,green:0.71,blue:0.53) : Brand.accent)
    }

    private var phone: some View {
        VStack(spacing:6) {
            HStack(spacing:11) {
                symbol("iphone.gen3", .teal)
                VStack(alignment:.leading,spacing:3) {
                    Text(tr("android")).fontWeight(.medium)
                    Text(model.android ? (model.sample.phone ?? (model.minutes > 0 ? tr("timed") : tr("notFound"))) : tr("phoneOff"))
                        .font(.caption).lineLimit(1).truncationMode(.tail).foregroundStyle(.secondary)
                }
                Spacer(minLength:4)
                toggle(tr("android"), model.android, model.setAndroid)
            }
            if model.android { timer.padding(.leading,43) }
        }
        .help(tr("phoneHelp"))
    }

    private var service: some View {
        VStack(alignment:.leading,spacing:8) {
            HStack(spacing:7) {
                Image(systemName:"macbook").foregroundStyle(.orange)
                Text(tr("lid")).fontWeight(.semibold)
                Spacer()
                Button(model.sample.present ? tr("repair") : tr("setup")) { model.configure() }
                    .controlSize(.small).disabled(model.setup == .installing)
            }
            Group {
                if model.setup == .failed || model.lid == .unavailable {
                    Text(tr("failed"))
                    Button(tr("openSettings")) { SMAppService.openSystemSettingsLoginItems() }.buttonStyle(.link)
                } else if model.setup == .installing {
                    Text(tr("approval"))
                } else if model.lid == .failure {
                    Text(tr("powerFailure"))
                } else {
                    Text(tr("installHelp"))
                }
            }
            .font(.system(size:11.5)).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
        }
        .padding(12).background(Color.orange.opacity(0.10),in:RoundedRectangle(cornerRadius:12))
    }

    private var footer: some View {
        HStack(spacing:10) {
            Menu {
                Text("RedEyes  ·  1.0")
                Menu(tr("language")) {
                    Picker(tr("language"),selection: Binding(get:{model.language},set:model.setLanguage)) {
                        Text(tr("system")).tag("")
                        ForEach(Languages.supported.indices, id:\.self) { i in
                            Text(Languages.names[i]).tag(Languages.supported[i])
                        }
                    }.pickerStyle(.inline)
                }
                if model.sample.ready {
                    Text(tr("installed"))
                } else {
                    Button(tr("setupLid")) { model.configure() }
                }
                if model.sample.present {
                    Button(tr("uninstall")) { model.configure(remove:true) }
                }
                Button(tr("items")) { SMAppService.openSystemSettingsLoginItems() }
                Divider()
                Button(tr("help")) {
                    NSWorkspace.shared.open(Languages.resource("Instructions.txt"))
                }
            } label: { Image(systemName:"gearshape").font(.system(size:15)) }
            .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize().accessibilityLabel(tr("settings"))
            .help(tr("settingsHelp"))
            if let battery = model.sample.power.percent {
                HStack(spacing:4) {
                    Image(systemName:batteryIcon(battery))
                    Text("Mac \(battery)%").monospacedDigit()
                }
                .font(.system(size:11.5))
                .help(tr("batteryHelp"))
            }
            Spacer()
            Button { NSApp.terminate(nil) } label: {
                HStack(spacing:6) { Text(tr("quit")); Text("⌘Q").opacity(0.75) }
            }
            .keyboardShortcut("q",modifiers:.command).buttonStyle(.plain)
            .help(tr("quitHelp"))
        }.foregroundStyle(.secondary)
    }

    var body: some View {
        VStack(alignment:.leading,spacing:0) {
            HStack(spacing:9) {
                Text(Brand.name).font(.system(size:19,weight:.bold,design:.rounded))
                Spacer()
                Text(model.enabled ? tr("on") : tr("off")).font(.system(size:12)).foregroundStyle(.secondary)
                toggle("RedEyes",model.enabled,model.setEnabled)
            }
            .padding(.bottom,12)
            hero
            if model.issue && model.enabled {
                service.padding(.top,12)
            }
            VStack(alignment:.leading,spacing:12) {
                tasks
                Divider().padding(.leading,43)
                phone
            }.padding(.top,16).padding(.bottom,13).disabled(!model.enabled).opacity(model.enabled ? 1 : 0.55)
            Divider()
            HStack(spacing:11) {
                symbol("arrow.clockwise.circle",.secondary)
                Text(tr("login")).fontWeight(.medium)
                Spacer()
                toggle(tr("login"),model.login,model.setLogin)
            }.padding(.vertical,12)
            if model.loginBlocked {
                Button(tr("loginAllow")) { SMAppService.openSystemSettingsLoginItems() }
                    .buttonStyle(.link).font(.caption).padding(.bottom,10)
            }
            Divider()
            footer.padding(.top,12)
        }
        .font(.system(size:13)).padding(.horizontal,inset).padding(.top,15).padding(.bottom,14)
        .frame(width:348).fixedSize(horizontal:false,vertical:true)
    }
}

private struct DashboardSwitch: ToggleStyle {
    @Environment(\.accessibilityReduceMotion) private var reduced
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            Capsule().fill(configuration.isOn ? Brand.accent : Color.secondary.opacity(0.29))
                .frame(width:39,height:23)
                .overlay(alignment:configuration.isOn ? .trailing : .leading) {
                    Circle().fill(.white).frame(width:19,height:19)
                        .shadow(color:.black.opacity(0.18),radius:1.6,y:0.8).padding(2)
                }
                .contentShape(Rectangle())
                .animation(reduced ? nil : .easeInOut(duration:0.14),value:configuration.isOn)
        }.buttonStyle(.plain)
    }
}
