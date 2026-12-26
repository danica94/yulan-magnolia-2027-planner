import AppKit
import WebKit
import ServiceManagement
import CryptoKit

// 中英文：编译时加 -D EN 就是英文版
#if EN
func T(_ zh: String, _ en: String) -> String { en }
#else
func T(_ zh: String, _ en: String) -> String { zh }
#endif

// MARK: 记录文件
enum Store {
    static let fm = FileManager.default
    static let dir: URL = {
        #if TEST
        if let p = ProcessInfo.processInfo.environment["YULAN_DIR"] { return URL(fileURLWithPath: p) }
        #endif
        return fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent(T("玉兰手帐", "Magnolia Planner"))
    }()
    static var file: URL { dir.appendingPathComponent(T("手帐记录.json", "planner.json")) }
    static var backups: URL { dir.appendingPathComponent(T("每日备份", "Daily backups")) }
    static func stamp(_ f: String) -> String { let d = DateFormatter(); d.locale = Locale(identifier: "en_US_POSIX"); d.dateFormat = f; return d.string(from: Date()) }

    static func valid(_ d: Data) -> Bool {
        guard let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { return false }
        return o["days"] is [String: Any] && o["weeks"] is [String: Any]
    }
    // 先写到旁边的临时文件、确认落盘，再整个换上去：中途断电也不会留下半截文件
    static func write(_ d: Data, to u: URL) throws {
        try fm.createDirectory(at: u.deletingLastPathComponent(), withIntermediateDirectories: true)
        let t = u.deletingLastPathComponent().appendingPathComponent("." + u.lastPathComponent + ".tmp")
        guard fm.createFile(atPath: t.path, contents: nil, attributes: [.posixPermissions: 0o600]) else { throw CocoaError(.fileWriteUnknown) }
        let h = try FileHandle(forWritingTo: t)
        do { try h.write(contentsOf: d); try h.synchronize(); try h.close() } catch { try? h.close(); try? fm.removeItem(at: t); throw error }
        guard rename(t.path, u.path) == 0 else { try? fm.removeItem(at: t); throw CocoaError(.fileWriteUnknown) }
    }
    static func days() -> [URL] {
        ((try? fm.contentsOfDirectory(at: backups, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.lastPathComponent.range(of: #"^\d{4}-\d{2}-\d{2}\.json$"#, options: .regularExpression) != nil }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
    }
    static func save(_ s: String) -> Bool {
        let d = Data(s.utf8)
        guard valid(d) else { return false }
        do { try write(d, to: file) } catch { NSLog("save failed: \(error)"); return false }
        backup(d); return true
    }
    // 每天一份，当天不断更新；全部保留（每份只有几 KB）
    static func backup(_ d: Data) {
        do { try write(d, to: backups.appendingPathComponent(stamp("yyyy-MM-dd") + ".json")) } catch { NSLog("backup failed: \(error)") }
        Cloud.soon()
    }
    // 读不出来时，原文件改名留着，换最近一份好的备份
    static func load() -> (json: String, note: String?) {
        let empty = #"{"days":{},"weeks":{}}"#
        let there = fm.fileExists(atPath: file.path)
        if there, let d = try? Data(contentsOf: file), valid(d) { return (String(decoding: d, as: UTF8.self), nil) }
        if there {
            let aside = dir.appendingPathComponent(T("打不开的记录 ", "Unreadable record ") + stamp("yyyy-MM-dd HH.mm.ss") + ".json")
            try? fm.moveItem(at: file, to: aside)
        }
        for u in days() { if let d = try? Data(contentsOf: u), valid(d) {
            try? write(d, to: file)
            return (String(decoding: d, as: UTF8.self), T("记录文件打不开了，已换成 \(u.deletingPathExtension().lastPathComponent) 的备份", "The record file could not be opened, so the backup from \(u.deletingPathExtension().lastPathComponent) is being used"))
        } }
        return (empty, there ? T("记录文件打不开，也没有找到备份。原文件还留着，没有删", "The record file could not be opened and no backup was found. The original file is still there; nothing was deleted") : nil)
    }
}

// MARK: 自动存一份到 iCloud 云盘：每天一份留 30 天，每月一份一直留着
enum Cloud {
    static let q = DispatchQueue(label: "yulan.cloud", qos: .utility), ud = UserDefaults.standard
    static var later: DispatchWorkItem?
    static var root: URL {
        #if TEST
        return URL(fileURLWithPath: ProcessInfo.processInfo.environment["YULAN_CLOUD"] ?? "/nonexistent")
        #else
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Mobile Documents/com~apple~CloudDocs")
        #endif
    }
    static var dir: URL { root.appendingPathComponent(T("玉兰手帐备份", "Magnolia Planner Backups")) }
    static var on: Bool { get { ud.object(forKey: "cloud") as? Bool ?? false } set { ud.set(newValue, forKey: "cloud") } }
    static var last: Date? { ud.object(forKey: "cloudLast") as? Date }
    static func soon(_ s: Double = 20) {
        DispatchQueue.main.async { later?.cancel(); let w = DispatchWorkItem { now() }; later = w; q.asyncAfter(deadline: .now() + s, execute: w) }
    }
    static func now() {
        guard on else { return }
        do {
            let fm = FileManager.default
            // 没开 iCloud 云盘的人：不算失败，也不提醒，只在本机备份
            guard fm.fileExists(atPath: root.path) else { ud.set(true, forKey: "cloudNone"); ud.removeObject(forKey: "cloudFail"); return }
            ud.removeObject(forKey: "cloudNone")
            let ds = Store.days(); guard !ds.isEmpty else { return }
            var sent = ud.dictionary(forKey: "cloudSent") as? [String: String] ?? [:], month = Set<String>()
            func put(_ d: Data, _ name: String) throws {
                let u = dir.appendingPathComponent(name), h = SHA256.hash(data: d).map { String(format: "%02x", $0) }.joined()
                if sent[name] == h, fm.fileExists(atPath: u.path) { return }
                try Store.write(d, to: u); sent[name] = h
            }
            for u in ds {
                guard let d = try? Data(contentsOf: u), Store.valid(d) else { continue }
                let n = u.lastPathComponent, m = String(n.prefix(7))
                try put(d, T("每天/", "Daily/") + n)
                if month.insert(m).inserted { try put(d, T("每月/", "Monthly/") + m + ".json") }
            }
            for n in sent.keys.filter({ $0.hasPrefix(T("每天/", "Daily/")) }).sorted(by: >).dropFirst(30) { try? fm.removeItem(at: dir.appendingPathComponent(n)); sent[n] = nil }
            ud.set(sent, forKey: "cloudSent"); ud.set(Date(), forKey: "cloudLast"); ud.removeObject(forKey: "cloudFail")
        } catch { NSLog("cloud failed: \(error)"); if ud.object(forKey: "cloudFail") == nil { ud.set(Date(), forKey: "cloudFail") }; soon(1800) }
    }
    static var status: String {
        if !on { return T("iCloud 备份已关闭", "iCloud backup is off") }
        if ud.bool(forKey: "cloudNone") { return T("没有开启 iCloud 云盘，只在本机备份", "iCloud Drive is off; backing up on this Mac only") }
        let f = DateFormatter(); f.locale = Locale(identifier: T("zh_CN", "en_US")); f.dateFormat = T("M月d日 HH:mm", "MMM d, HH:mm")
        let t = last.map { T("上次备份：", "Last backup: ") + f.string(from: $0) } ?? T("还没有备份过", "No backup yet")
        return ud.object(forKey: "cloudFail") == nil ? t : t + T("（最近一次没成功，会自动重试）", " (the last try failed; it will try again)")
    }
    // 连续三天没备份成功才提醒，提醒过就再等三天
    static func overdue() -> Bool {
        guard on, let f = ud.object(forKey: "cloudFail") as? Date, Date().timeIntervalSince(f) > 3 * 86400 else { return false }
        if let w = ud.object(forKey: "cloudWarned") as? Date, Date().timeIntervalSince(w) < 3 * 86400 { return false }
        ud.set(Date(), forKey: "cloudWarned"); return true
    }
}

// MARK: 一键导出：一份能读的文档、一份表格、一份原始记录
enum Export {
    typealias O = [String: Any]
    static func s(_ o: O?, _ k: String) -> String { (o?[k] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
    static func todos(_ x: O, _ r: Range<Int>) -> [(String, Bool)] {
        let a = x["todo"] as? [O] ?? []
        return r.compactMap { $0 < a.count ? a[$0] : nil }.map { (s($0, "t"), $0["d"] as? Bool ?? false) }.filter { !$0.0.isEmpty }
    }
    static let mood = [1: T("花苞", "Bud"), 2: T("半开", "Half open"), 3: T("盛开", "Full bloom")]
    // 一周安排里已经同步到待办的，不再重复列
    static func plan(_ x: O) -> String {
        var p = (x["todo"] as? [O] ?? []).compactMap { $0["p"] as? String }
        return s(x, "plan").components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { l in
            if l.isEmpty { return false }; if let i = p.firstIndex(of: l) { p.remove(at: i); return false }; return true }.joined(separator: "\n")
    }
    static func date(_ k: String) -> Date? { let p = k.split(separator: "-").compactMap { Int($0) }; return p.count == 3 ? Calendar(identifier: .gregorian).date(from: DateComponents(year: p[0], month: p[1], day: p[2], hour: 12)) : nil }
    static func name(_ k: String, _ f: String) -> String { guard let d = date(k) else { return k }; let m = DateFormatter(); m.locale = Locale(identifier: T("zh_CN", "en_US")); m.calendar = Calendar(identifier: .gregorian); m.dateFormat = f; return m.string(from: d) }
    static func monday(_ k: String) -> String {
        guard let d = date(k) else { return k }
        let c = Calendar(identifier: .gregorian), w = (c.component(.weekday, from: d) + 5) % 7, m = c.date(byAdding: .day, value: -w, to: d)!
        let p = c.dateComponents([.year, .month, .day], from: m); return String(format: "%04d-%02d-%02d", p.year!, p.month!, p.day!)
    }
    static func filled(_ x: O) -> Bool { !(s(x, "today") + s(x, "idea") + s(x, "fb") + s(x, "plan")).isEmpty || !todos(x, 0..<99).isEmpty || (x["mood"] as? Int ?? 0) > 0 }
    static func doc(_ o: O) throws -> Data {
        let out = NSMutableAttributedString(), days = o["days"] as? [String: O] ?? [:], weeks = o["weeks"] as? [String: O] ?? [:]
        func p(_ t: String, _ size: CGFloat, bold: Bool = false, grey: Bool = false, before: CGFloat = 0, after: CGFloat = 4) {
            let st = NSMutableParagraphStyle(); st.paragraphSpacingBefore = before; st.paragraphSpacing = after; st.lineHeightMultiple = 1.25
            let f = NSFont(name: bold ? "PingFangSC-Semibold" : "PingFangSC-Regular", size: size) ?? .systemFont(ofSize: size)
            out.append(NSAttributedString(string: t + "\n", attributes: [.font: f, .paragraphStyle: st, .foregroundColor: grey ? NSColor(white: 0.45, alpha: 1) : NSColor.black]))
        }
        func part(_ h: String, _ t: String) { if !t.isEmpty { p(h, 10, grey: true, before: 6, after: 1); p(t, 12) } }
        let ks = days.keys.filter { filled(days[$0]!) }, ws = weeks.keys.filter { !(s(weeks[$0], "focus") + s(weeks[$0], "joy")).isEmpty }
        p(T("玉兰手帐", "Magnolia Planner"), 22, bold: true, after: 2); p(T("导出于 ", "Exported on ") + name(Store.stamp("yyyy-MM-dd"), T("yyyy年M月d日", "MMMM d, yyyy")) + T("，共 \(ks.count) 天", ", \(ks.count) days"), 10, grey: true, after: 10)
        var month = ""
        for w in Set(ks.map(monday) + ws).sorted() {
            if ws.contains(w) { p(name(w, T("M月d日", "'Week of' MMM d")) + T("这一周", ""), 13, bold: true, before: 16); part("Focus", s(weeks[w], "focus")); part("Little joys", s(weeks[w], "joy")) }
            for k in ks.filter({ monday($0) == w }).sorted() {
                let x = days[k]!, m = name(k, T("yyyy年M月", "MMMM yyyy")); if m != month { month = m; p(m, 17, bold: true, before: 22) }
                p(name(k, T("M月d日 EEEE", "EEEE, MMMM d")), 13, bold: true, before: 14)
                part(T("心情", "Mood"), mood[x["mood"] as? Int ?? 0] ?? "")
                part("Today", s(x, "today"))
                for (h, r) in [("Top priority", 0..<4), ("Other to do", 4..<99)] { part(h, todos(x, r).map { ($0.1 ? "☑ " : "☐ ") + $0.0 }.joined(separator: "\n")) }
                part(T("一周安排", "Week plan"), plan(x)); part("New ideas", s(x, "idea")); part("Feedback", s(x, "fb"))
            }
        }
        return try out.data(from: NSRange(location: 0, length: out.length), documentAttributes: [.documentType: NSAttributedString.DocumentType.officeOpenXML])
    }
    static func csv(_ o: O) -> Data {
        // 以 = + - @ 开头的格子前面垫一个空格，免得表格软件当成公式
        func q(_ t: String) -> String { "\"" + ("=+-@".contains(t.first ?? "a") ? " " + t : t).replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        let days = o["days"] as? [String: O] ?? [:], weeks = o["weeks"] as? [String: O] ?? [:]
        var rows = [[T("日期", "Date"), T("星期", "Weekday"), T("心情", "Mood"), "Today", T("已完成", "Done"), T("未完成", "Not done"), T("一周安排", "Week plan"), "New ideas", "Feedback", T("本周 Focus", "Week focus"), T("本周 Little joys", "Week little joys")]]
        var ks = Set(days.keys.filter { filled(days[$0]!) })
        for (w, v) in weeks where !(s(v, "focus") + s(v, "joy")).isEmpty { ks.insert(w) }
        for k in ks.sorted() {
            let x = days[k] ?? [:], t = todos(x, 0..<99), w = weeks[monday(k)]
            rows.append([k, name(k, "EEEE"), mood[x["mood"] as? Int ?? 0] ?? "", s(x, "today"), t.filter(\.1).map(\.0).joined(separator: "\n"), t.filter { !$0.1 }.map(\.0).joined(separator: "\n"), plan(x), s(x, "idea"), s(x, "fb"), s(w, "focus"), s(w, "joy")])
        }
        return Data(("\u{FEFF}" + rows.map { $0.map(q).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n").utf8)
    }
    static func run(into base: URL) throws -> URL {
        // 还什么都没写过时没有记录文件：照样导出一份空的
        let d = FileManager.default.fileExists(atPath: Store.file.path) ? try Data(contentsOf: Store.file) : Data(#"{"days":{},"weeks":{}}"#.utf8)
        guard Store.valid(d), let o = try JSONSerialization.jsonObject(with: d) as? O else { throw CocoaError(.fileReadCorruptFile) }
        let fm = FileManager.default, n = T("玉兰手帐导出 ", "Magnolia Planner export ") + Store.stamp("yyyy-MM-dd"); var u = base.appendingPathComponent(n), i = 2
        while fm.fileExists(atPath: u.path) { u = base.appendingPathComponent("\(n) (\(i))"); i += 1 }
        let a = try doc(o), b = csv(o)
        try Store.write(a, to: u.appendingPathComponent(T("玉兰手帐.docx", "Magnolia Planner.docx"))); try Store.write(b, to: u.appendingPathComponent(T("玉兰手帐.csv", "Magnolia Planner.csv"))); try Store.write(d, to: u.appendingPathComponent(T("手帐记录.json", "planner.json")))
        return u
    }
}

// MARK: 桌面上的那本
final class Book: NSView {
    static let ratio: CGFloat = 800.0 / 1010.0
    var covers = [NSImage]()
    var cover = 0 { didSet { needsDisplay = true } }
    var onOpen: () -> Void = {}, onHover: () -> Void = {}, onMoved: () -> Void = {}
    private var from = NSPoint.zero, frame0 = NSRect.zero, moved = false, sizing = false
    override var mouseDownCanMoveWindow: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func draw(_ r: NSRect) {
        NSGraphicsContext.current?.imageInterpolation = .high
        covers[cover].draw(in: bounds, from: .zero, operation: .sourceOver, fraction: 1)
    }
    override func updateTrackingAreas() {
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
    }
    override func mouseEntered(with e: NSEvent) { onHover(); lift(true) }
    override func mouseExited(with e: NSEvent) { lift(false) }
    func lift(_ up: Bool) {
        guard let l = layer, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { return }
        CATransaction.begin(); CATransaction.setAnimationDuration(0.22)
        l.sublayerTransform = CATransform3DIdentity; l.setAffineTransform(up ? CGAffineTransform(translationX: 0, y: 3) : .identity)
        CATransaction.commit()
    }
    var corner: NSRect { NSRect(x: bounds.maxX - 34, y: 0, width: 34, height: 34) }
    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .pointingHand)
        if #available(macOS 15, *) { addCursorRect(corner, cursor: .frameResize(position: .bottomRight, directions: .all)) }
    }
    override func mouseDown(with e: NSEvent) {
        from = NSEvent.mouseLocation; frame0 = window!.frame; moved = false
        sizing = corner.contains(convert(e.locationInWindow, from: nil))
    }
    override func mouseDragged(with e: NSEvent) {
        let p = NSEvent.mouseLocation, dx = p.x - from.x, dy = p.y - from.y
        if !moved && hypot(dx, dy) < 4 { return }
        moved = true
        if sizing {
            let h = min(900, max(110, frame0.height + (dx / Book.ratio - dy) / 2))
            window!.setFrame(NSRect(x: frame0.minX, y: frame0.maxY - h, width: h * Book.ratio, height: h), display: true)
        } else { window!.setFrameOrigin(NSPoint(x: frame0.minX + dx, y: frame0.minY + dy)) }
    }
    override func mouseUp(with e: NSEvent) { if moved { onMoved() } else if !sizing { onOpen() } }
    override func isAccessibilityElement() -> Bool { true }
    override func accessibilityRole() -> NSAccessibility.Role? { .button }
    override func accessibilityLabel() -> String? { T("玉兰手帐，翻开", "Magnolia Planner, open") }
    override func accessibilityPerformPress() -> Bool { onOpen(); return true }
}

final class Reader: WKWebView {
    override func willOpenMenu(_ menu: NSMenu, with event: NSEvent) {
        let keep: Set<String> = ["WKMenuItemIdentifierCopy", "WKMenuItemIdentifierCut", "WKMenuItemIdentifierPaste", "WKMenuItemIdentifierLookUp", "WKMenuItemIdentifierTranslate"]
        menu.items.filter { !keep.contains($0.identifier?.rawValue ?? "") && !$0.isSeparatorItem }.forEach(menu.removeItem)
        while menu.items.first?.isSeparatorItem == true { menu.removeItem(at: 0) }
    }
}

// MARK: 新版本提醒：每天最多向 GitHub 问一次最新版本号。只读版本号，不发送任何手帐内容；没网就安静跳过
enum Update {
    static let page = URL(string: "https://github.com/danica94/yulan-magnolia-2027-planner/releases/latest")!
    static var api: URL {
        #if TEST
        if let p = ProcessInfo.processInfo.environment["YULAN_UPDATE"] { return URL(string: p)! }
        #endif
        return URL(string: "https://api.github.com/repos/danica94/yulan-magnolia-2027-planner/releases/latest")!
    }
    static var current: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0" }
    static func parts(_ v: String) -> [Int] { v.trimmingCharacters(in: CharacterSet(charactersIn: "vV ")).split(separator: ".").map { Int($0) ?? 0 } }
    static func newer(_ a: String, than b: String) -> Bool {
        let x = parts(a), y = parts(b)
        for i in 0..<max(x.count, y.count) { let m = i < x.count ? x[i] : 0, n = i < y.count ? y[i] : 0; if m != n { return m > n } }
        return false
    }
    static func alert(_ v: String) -> NSAlert {
        let a = NSAlert(); a.messageText = T("玉兰手帐有新版本 \(v)", "A new version of Magnolia Planner is available: \(v)")
        a.informativeText = T("下载后用新的 app 替换掉旧的就行，你写的内容不会受影响。\n\n你现在用的是 \(Update.current)。",
                          "Download it and replace the old app with the new one. Your writing is not affected.\n\nYou have \(Update.current).")
        a.addButton(withTitle: T("去下载", "Download")); a.addButton(withTitle: T("以后再说", "Not now"))
        return a
    }
    // 结果：.some(版本号) 有新版；.some(nil) 已是最新；nil 没问到（没网等）
    static func fetch(_ done: @escaping (String??) -> Void) {
        var r = URLRequest(url: api, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        r.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        URLSession.shared.dataTask(with: r) { d, resp, _ in
            var out: String?? = nil
            if let d = d, (resp as? HTTPURLResponse).map({ $0.statusCode == 200 }) ?? true,
               let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any], let tag = j["tag_name"] as? String {
                let v = tag.trimmingCharacters(in: CharacterSet(charactersIn: "vV "))
                out = .some(newer(v, than: current) ? v : nil)
            }
            DispatchQueue.main.async { done(out) }
        }.resume()
    }
}

final class App: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuDelegate, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler, WKScriptMessageHandlerWithReply {
    let ud = UserDefaults.standard
    var desk: NSWindow!, book: Book!, win: NSWindow?, web: Reader?, ready = false, want = false, first = true, rest: Timer?, t0 = Date()

    func applicationDidFinishLaunching(_ n: Notification) {
        NSApp.setActivationPolicy(.accessory)
        NSApp.applicationIconImage = NSImage(contentsOf: Bundle.main.url(forResource: "AppIcon", withExtension: "icns")!)
        #if TEST
        if ProcessInfo.processInfo.environment["YULAN_UPDATE"] != nil {
            print("version", Update.current, "| 1.10>1.9", Update.newer("1.10", than: "1.9"), "| 1.1>1.1", Update.newer("v1.1", than: "1.1"), "| 1.0>1.1", Update.newer("1.0", than: "1.1"))
            Update.fetch { r in
                print("update:", r == nil ? "no answer" : (r! == nil ? "up to date" : "new \(r!!)"))
                if let v = r ?? nil, let out = ProcessInfo.processInfo.environment["YULAN_SHOT"] {
                    let a = Update.alert(v); a.layout(); let c = a.window.contentView!
                    if let b = c.bitmapImageRepForCachingDisplay(in: c.bounds) { c.cacheDisplay(in: c.bounds, to: b); try? b.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: out)) }
                }
                exit(0)
            }
            return
        }
        #endif
        buildMenu(); buildDesk()
        NotificationCenter.default.addObserver(self, selector: #selector(fitScreen), name: NSApplication.didChangeScreenParametersNotification, object: nil)
        #if !TEST
        // 直接在"下载"里打开时，macOS 会把 app 放到临时位置运行：这时不登记开机启动，并提醒先拖进"应用程序"
        if Bundle.main.bundlePath.contains("/AppTranslocation/") {
            warn(T("请先把玉兰手帐拖到“应用程序”文件夹，再从那里打开。\n\n现在可以照常使用，写的内容也会保存；但开机自动出现要等移好之后才会生效。",
                   "Please move Magnolia Planner to your Applications folder and open it from there.\n\nYou can use it now and your writing is saved, but Open at login only works once it has been moved."))
        } else if !ud.bool(forKey: "askedLogin") { ud.set(true, forKey: "askedLogin"); do { try SMAppService.mainApp.register() } catch { NSLog("login item: \(error)") } }
        NSLog("login item status %ld", SMAppService.mainApp.status.rawValue)
        DispatchQueue.main.asyncAfter(deadline: .now() + 15) { self.checkUpdate() }
        #else
        Tester.start(self)
        #endif
    }
    // 每天第一次（启动后、或翻开本子时）问一次；问到了才记下今天，没网下次再问
    func checkUpdate() {
        let day = ISO8601DateFormatter.string(from: Date(), timeZone: .current, formatOptions: [.withFullDate])
        if ud.string(forKey: "updateDay") == day { return }
        Update.fetch { r in
            guard let r = r else { return }
            self.ud.set(day, forKey: "updateDay")
            guard let v = r else { return }
            NSApp.activate(ignoringOtherApps: true)
            let a = Update.alert(v)
            if a.runModal() == .alertFirstButtonReturn { NSWorkspace.shared.open(Update.page) }
        }
    }
    func applicationShouldHandleReopen(_ a: NSApplication, hasVisibleWindows f: Bool) -> Bool { open(); return false }

    // MARK: 桌面
    func buildDesk() {
        book = Book(); book.wantsLayer = true
        book.covers = [0, 1].map { NSImage(contentsOf: Bundle.main.url(forResource: "desk\($0)", withExtension: "png")!)! }
        book.cover = ud.integer(forKey: "cover") == 1 ? 1 : 0
        let s = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame, h: CGFloat = 178
        var f = NSRect(x: s.minX + 60, y: s.maxY - h - 50, width: h * Book.ratio, height: h)
        if let t = ud.string(forKey: "desk") { let r = NSRectFromString(t); if r.height > 100 { f = r } }
        desk = NSWindow(contentRect: f, styleMask: .borderless, backing: .buffered, defer: false)
        desk.isOpaque = false; desk.backgroundColor = .clear; desk.hasShadow = false; desk.isReleasedWhenClosed = false
        desk.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        desk.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenNone]
        desk.title = T("玉兰手帐", "Magnolia Planner"); desk.animationBehavior = .none
        desk.contentView = book
        book.onOpen = { [weak self] in self?.open() }
        book.onHover = { [weak self] in self?.warm() }
        book.onMoved = { [weak self] in guard let s = self else { return }; s.ud.set(NSStringFromRect(s.desk.frame), forKey: "desk") }
        let m = NSMenu(); m.delegate = self; book.menu = m
        fitScreen(); desk.orderFrontRegardless(); Cloud.soon(3)
    }
    @objc func fitScreen() {
        let f = desk.frame
        if NSScreen.screens.contains(where: { let i = $0.visibleFrame.intersection(f); return i.width > 60 && i.height > 60 }) { return }
        let s = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
        desk.setFrameOrigin(NSPoint(x: s.minX + 60, y: s.maxY - f.height - 50))
    }
    func menuNeedsUpdate(_ m: NSMenu) {
        m.removeAllItems()
        func add(_ t: String, _ a: Selector, _ tag: Int = 0, on: Bool = false, to x: NSMenu? = nil) { let i = NSMenuItem(title: t, action: a, keyEquivalent: ""); i.target = self; i.tag = tag; i.state = on ? .on : .off; (x ?? m).addItem(i) }
        func sub(_ t: String) -> NSMenu { let i = NSMenuItem(title: t, action: nil, keyEquivalent: ""), x = NSMenu(); i.submenu = x; m.addItem(i); return x }
        add(T("翻开手帐", "Open the planner"), #selector(open)); m.addItem(.separator())
        let c = sub(T("封面", "Cover")); add(T("红墙", "Red wall"), #selector(pickCover), 0, on: book.cover == 0, to: c); add(T("黄墙", "Yellow wall"), #selector(pickCover), 1, on: book.cover == 1, to: c)
        let z = sub(T("大小", "Size")), h = Int(desk.frame.height.rounded()); for (t, v) in [(T("和小组件一样", "Widget size"), 178), (T("中", "Medium"), 240), (T("大", "Large"), 330), (T("特大", "Extra large"), 440)] { add(t, #selector(size), v, on: h == v, to: z) }
        m.addItem(.separator())
        let b = sub(T("恢复到某一天的备份", "Restore a day's backup")), ds = Store.days()
        // 备份按月分组，一年下来菜单也不会太长
        var mo: [String: NSMenu] = [:]
        for (i, u) in ds.enumerated() {
            let n = u.deletingPathExtension().lastPathComponent, k = String(n.prefix(7))
            if mo[k] == nil { let it = NSMenuItem(title: k, action: nil, keyEquivalent: ""); let m2 = NSMenu(); it.submenu = m2; b.addItem(it); mo[k] = m2 }
            add(n, #selector(restore), i, to: mo[k]!)
        }
        if ds.isEmpty { b.addItem(NSMenuItem(title: T("还没有备份", "No backups yet"), action: nil, keyEquivalent: "")) }
        add(T("打开存放记录的文件夹", "Open the records folder"), #selector(reveal))
        m.addItem(.separator()); add(T("一键导出", "Export everything"), #selector(export))
        add(T("自动备份到 iCloud", "Back up to iCloud automatically"), #selector(cloud), on: Cloud.on); m.addItem(NSMenuItem(title: Cloud.status, action: nil, keyEquivalent: "")); m.addItem(.separator())
        add(T("开机时自动出现", "Open at login"), #selector(login), on: SMAppService.mainApp.status == .enabled)
        m.addItem(.separator()); add(T("退出，并从桌面收起", "Quit and remove from desktop"), #selector(quit))
    }
    @objc func pickCover(_ i: NSMenuItem) {
        if let w = web, ready { w.evaluateJavaScript("setCover('\(i.tag)');dirty()") }
        else if let d = Store.load().json.data(using: .utf8), var o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] {
            o["cover"] = "\(i.tag)"; web = nil
            if let n = try? JSONSerialization.data(withJSONObject: o) { _ = Store.save(String(decoding: n, as: UTF8.self)) }
        }
        showCover(i.tag)
    }
    func showCover(_ n: Int) { book.cover = n == 1 ? 1 : 0; ud.set(book.cover, forKey: "cover") }
    @objc func size(_ i: NSMenuItem) { let f = desk.frame, h = CGFloat(i.tag); desk.setFrame(NSRect(x: f.minX, y: f.maxY - h, width: h * Book.ratio, height: h), display: true, animate: true); book.onMoved() }
    @objc func reveal() { try? FileManager.default.createDirectory(at: Store.dir, withIntermediateDirectories: true); NSWorkspace.shared.open(Store.dir) }
    @objc func cloud() { Cloud.on.toggle(); if Cloud.on { Cloud.soon(0) } }
    @objc func export() {
        flush { ok in
            guard ok else { self.warn(T("刚才写的还没能保存，所以没有导出。请再试一次。", "Your latest writing has not been saved yet, so nothing was exported. Please try again.")); return }
            do { NSWorkspace.shared.activateFileViewerSelecting([try Export.run(into: FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0])]) }
            catch { NSLog("export failed: \(error)"); self.warn(T("没能导出到“下载”文件夹。手帐里的内容没有变。如果刚才系统问过是否允许访问“下载”，请选允许，再试一次。", "Could not export to your Downloads folder. Nothing in the planner has changed. If macOS asked for access to Downloads, choose Allow and try again.")) }
        }
    }
    @objc func login() {
        let s = SMAppService.mainApp
        do { if s.status == .enabled { try s.unregister() } else { try s.register() } } catch { SMAppService.openSystemSettingsLoginItems() }
        if s.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
    }
    @objc func quit() { NSApp.terminate(nil) }
    @objc func restore(_ i: NSMenuItem) {
        let ds = Store.days(); guard i.tag < ds.count else { return }
        let u = ds[i.tag], name = u.deletingPathExtension().lastPathComponent, a = NSAlert()
        a.messageText = T("恢复到 \(name) 的备份？", "Restore the backup from \(name)?")
        a.informativeText = T("手帐会变回那天最后的样子。现在的内容会先另存一份，放在同一个文件夹里，不会丢。", "The planner will go back to how it was at the end of that day. What you have now is saved first, in the same folder, so nothing is lost.")
        a.addButton(withTitle: T("恢复", "Restore")); a.addButton(withTitle: T("取消", "Cancel")); NSApp.activate(ignoringOtherApps: true)
        guard a.runModal() == .alertFirstButtonReturn else { return }
        flush { ok in
            guard ok else { self.warn(T("现在的内容没能保存，所以没有恢复。", "What you have now could not be saved, so nothing was restored.")); return }
            if !self.swap(u) { self.warn(T("这份备份打不开，手帐没有改动。", "This backup could not be opened. The planner has not changed.")) }
        }
    }
    func swap(_ u: URL) -> Bool {
        guard let d = try? Data(contentsOf: u), Store.valid(d) else { return false }
        if let now = try? Data(contentsOf: Store.file) {
            do { try Store.write(now, to: Store.dir.appendingPathComponent(T("恢复前的记录 ", "Record before restore ") + Store.stamp("yyyy-MM-dd HH.mm.ss") + ".json")) } catch { return false }
        }
        guard Store.save(String(decoding: d, as: UTF8.self)) else { return false }
        let shown = win?.isVisible == true; drop(); if shown { open() }
        return true
    }
    func warn(_ t: String) { let a = NSAlert(); a.messageText = t; a.runModal() }

    // MARK: 翻开
    func warm() { rest?.invalidate(); if web == nil { load() } else { sleepLater() } }
    func load() {
        ready = false; first = true; t0 = Date()
        let (json, note) = Store.load()
        let c = WKWebViewConfiguration(); c.websiteDataStore = .nonPersistent()
        func js(_ s: String) -> String { String(decoding: try! JSONSerialization.data(withJSONObject: [s]), as: UTF8.self) }
        var src = "window.__DATA=JSON.parse(\(js(json))[0]);"
        if let n = note { src += "window.__NOTE=\(js(n))[0];" }
        #if TEST
        if let d = ProcessInfo.processInfo.environment["YULAN_NOW"] { src += "window.__now='\(d)';" }
        #endif
        c.userContentController.addUserScript(WKUserScript(source: src, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        c.userContentController.addScriptMessageHandler(self, contentWorld: .page, name: "save")
        for n in ["ready", "cover"] { c.userContentController.add(self, name: n) }
        let w = Reader(frame: NSRect(x: 0, y: 0, width: 1200, height: 815), configuration: c)
        w.navigationDelegate = self; w.uiDelegate = self; w.autoresizingMask = [.width, .height]; w.underPageBackgroundColor = NSColor(red: 0.91, green: 0.90, blue: 0.87, alpha: 1)
        web = w
        if let x = win { x.contentView = w }
        let u = Bundle.main.url(forResource: "index", withExtension: "html")!
        w.loadFileURL(u, allowingReadAccessTo: u)
        sleepLater()
    }
    func window() -> NSWindow {
        if let w = win { return w }
        let s = (desk.screen ?? NSScreen.main ?? NSScreen.screens[0]).visibleFrame, k = min(s.width * 0.92 / 134, s.height * 0.94 / 91)
        let f = NSRect(x: s.midX - 67 * k, y: s.midY - 45.5 * k, width: 134 * k, height: 91 * k)
        let w = NSWindow(contentRect: f, styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
        w.titlebarAppearsTransparent = true; w.titleVisibility = .hidden; w.title = T("玉兰手帐", "Magnolia Planner"); w.isReleasedWhenClosed = false
        w.backgroundColor = NSColor(red: 0.91, green: 0.90, blue: 0.87, alpha: 1); w.minSize = NSSize(width: 860, height: 590)
        w.collectionBehavior = [.fullScreenPrimary, .moveToActiveSpace]; w.delegate = self; w.animationBehavior = .documentWindow
        if !w.setFrameUsingName("reader") { w.setFrame(f, display: false) }
        w.setFrameAutosaveName("reader")
        win = w; return w
    }
    @objc func open() {
        rest?.invalidate(); want = true
        #if !TEST
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { self.checkUpdate() }
        #endif
        if web == nil { load() }
        let w = window(); if w.contentView !== web { w.contentView = web }
        if ready { show() } else { DispatchQueue.main.asyncAfter(deadline: .now() + 4) { if self.want { self.show() } } }
    }
    func show() {
        guard let w = win, want else { return }
        want = false; NSApp.setActivationPolicy(.regular); NSApp.activate(ignoringOtherApps: true)
        if w.isMiniaturized { w.deminiaturize(nil) }
        w.makeKeyAndOrderFront(nil); w.makeFirstResponder(web)
        if first { first = false; DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { self.web?.evaluateJavaScript("if(st.view=='cover')openCover()") } }
        else { web?.evaluateJavaScript("tick();if(st.view=='cover')openCover()") }
    }
    func flush(_ done: @escaping (Bool) -> Void) {
        guard let w = web, ready else { done(true); return }
        var over = false; let end = { (b: Bool) in if !over { over = true; done(b) } }
        w.callAsyncJavaScript("document.activeElement?.blur?.();return await flush()", arguments: [:], in: nil, in: .page) { r in if case .success(let v) = r { end(v as? Bool ?? false) } else { end(false) } }
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { end(false) }
    }
    // 关窗：先确认写进去了，再合上
    func windowShouldClose(_ s: NSWindow) -> Bool {
        flush { ok in
            if !ok { let a = NSAlert(); a.messageText = T("刚才写的还没能保存", "Your latest writing has not been saved yet"); a.informativeText = T("现在合上，最后写的几句可能会丢。", "If you close now, the last few lines may be lost."); a.addButton(withTitle: T("先不合上", "Keep it open")); a.addButton(withTitle: T("仍然合上", "Close anyway")); if a.runModal() == .alertFirstButtonReturn { return } }
            s.orderOut(nil); NSApp.setActivationPolicy(.accessory); Cloud.soon(1)
            if Cloud.overdue() { self.warn(T("已经有几天没能备份到 iCloud 了。手帐里的内容都在，这台电脑上的备份也照常。可以看看 iCloud 云盘是不是满了，或者退出了登录。", "The planner has not been able to back up to iCloud for a few days. Everything you wrote is still here, and the backups on this Mac continue as usual. Check whether iCloud Drive is full or signed out.")) }
            self.web?.evaluateJavaScript("if(T)T.end();if(st.view!='cover'){st={...st,view:'cover',date:TODAY,month:TODAY.slice(0,7)};face='';render()}")
            self.sleepLater()
        }
        return false
    }
    // 合上两分钟后把里面的内容从内存里放掉，桌面上只留一张封面
    func sleepLater() {
        rest?.invalidate(); rest = Timer.scheduledTimer(withTimeInterval: 120, repeats: false) { _ in
            if self.win?.isVisible == true || self.win?.isMiniaturized == true || self.want { return }
            self.flush { ok in if ok && self.win?.isVisible != true { self.drop() } }
        }
    }
    func drop() { if let w = web { w.configuration.userContentController.removeAllScriptMessageHandlers(); w.navigationDelegate = nil; if win?.contentView === w { win?.contentView = NSView() } }; web = nil; ready = false }
    func applicationShouldTerminate(_ a: NSApplication) -> NSApplication.TerminateReply {
        if web == nil || !ready { return .terminateNow }
        flush { ok in
            if !ok { let a = NSAlert(); a.messageText = T("刚才写的还没能保存", "Your latest writing has not been saved yet"); a.informativeText = T("现在退出，最后写的几句可能会丢。", "If you quit now, the last few lines may be lost."); a.addButton(withTitle: T("先不退出", "Don't quit")); a.addButton(withTitle: T("仍然退出", "Quit anyway")); NSApp.reply(toApplicationShouldTerminate: a.runModal() != .alertFirstButtonReturn); return }
            NSApp.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    // MARK: 网页这一侧
    func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
        guard m.webView === web else { return }
        if m.name == "ready" { ready = true; NSLog("ready %.2fs", Date().timeIntervalSince(t0)); if want { show() } }
        if m.name == "cover" { showCover(Int("\(m.body)") ?? 0) }
    }
    func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage, replyHandler r: @escaping (Any?, String?) -> Void) {
        guard m.webView === web, let s = m.body as? String else { r(false, nil); return }
        r(Store.save(s), nil)
    }
    func webView(_ w: WKWebView, decidePolicyFor a: WKNavigationAction, decisionHandler d: @escaping (WKNavigationActionPolicy) -> Void) {
        // 只许第一次载入；刷新会拿到旧内容，所以不让
        d(a.navigationType == .other && a.request.url?.isFileURL == true && !ready ? .allow : .cancel)
    }
    func webViewWebContentProcessDidTerminate(_ w: WKWebView) { let v = win?.isVisible == true; drop(); if v { open() } }

    // MARK: 顶部菜单（复制、粘贴、撤销都靠它）
    func buildMenu() {
        let bar = NSMenu()
        func top(_ t: String, _ items: [(String, Selector?, String, NSEvent.ModifierFlags)]) {
            let i = NSMenuItem(), m = NSMenu(title: t); i.submenu = m; bar.addItem(i)
            for (t, a, k, f) in items { if t == "-" { m.addItem(.separator()); continue }; let x = NSMenuItem(title: t, action: a, keyEquivalent: k); x.keyEquivalentModifierMask = f; m.addItem(x) }
        }
        let c = NSEvent.ModifierFlags.command
        top(T("玉兰手帐", "Magnolia Planner"), [(T("合上手帐", "Close the planner"), #selector(NSWindow.performClose(_:)), "q", c), (T("隐藏", "Hide"), #selector(NSApplication.hide(_:)), "h", c), ("-", nil, "", []), (T("一键导出", "Export everything"), #selector(export), "e", c), ("-", nil, "", []), (T("退出，并从桌面收起", "Quit and remove from desktop"), #selector(quit), "q", [.command, .option])])
        top(T("编辑", "Edit"), [(T("撤销", "Undo"), Selector(("undo:")), "z", c), (T("重做", "Redo"), Selector(("redo:")), "z", [.command, .shift]), ("-", nil, "", []), (T("剪切", "Cut"), #selector(NSText.cut(_:)), "x", c), (T("复制", "Copy"), #selector(NSText.copy(_:)), "c", c), (T("粘贴", "Paste"), #selector(NSText.paste(_:)), "v", c), (T("全选", "Select All"), #selector(NSText.selectAll(_:)), "a", c), ("-", nil, "", []), (T("查找", "Find"), #selector(find), "f", c)])
        top(T("窗口", "Window"), [(T("合上手帐", "Close the planner"), #selector(NSWindow.performClose(_:)), "w", c), (T("最小化", "Minimize"), #selector(NSWindow.performMiniaturize(_:)), "m", c), (T("全屏", "Full Screen"), #selector(NSWindow.toggleFullScreen(_:)), "f", [.command, .control])])
        NSApp.mainMenu = bar
    }
    @objc func find() { web?.evaluateJavaScript("openSearch()") }
}

let app = NSApplication.shared, me = App()
app.delegate = me
app.run()
