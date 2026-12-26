#if TEST
import AppKit
import WebKit
enum Tester {
    static func ev(_ a: App, _ t: NSEvent.EventType, _ p: NSPoint) -> NSEvent { NSEvent.mouseEvent(with: t, location: p, modifierFlags: [], timestamp: 0, windowNumber: a.desk.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)! }
    // 窗口压在最底下，连拍某一行，看点进去时亮度有没有跳
    static func flash(_ a: App) {
        let w = a.win!, s = NSScreen.main!.visibleFrame
        w.setFrame(NSRect(x: s.minX + 60, y: s.minY + 20, width: 1275, height: 876), display: true); w.orderBack(nil)
        typealias G = @convention(c) (CGRect, UInt32, UInt32, UInt32) -> Unmanaged<CGImage>?
        let g = unsafeBitCast(dlsym(dlopen(nil, RTLD_NOW), "CGWindowListCreateImage"), to: G.self)
        func grab() -> NSBitmapImageRep? { g(.null, 8, UInt32(w.windowNumber), 1).map { NSBitmapImageRep(cgImage: $0.takeRetainedValue()) } }
        func later(_ s: Double, _ f: @escaping () -> Void) { DispatchQueue.main.asyncAfter(deadline: .now() + s, execute: f) }
        later(2) { a.web!.evaluateJavaScript("openCover()"); later(2.5) {
            a.web!.evaluateJavaScript("(()=>{const r=document.querySelector('[data-k=t2]').getBoundingClientRect();return [r.x+r.width*.5,r.y+r.height*.5,innerWidth]})()") { v, _ in
                let q = (v as! [Double]); var out = [String]()
                func lum(_ b: NSBitmapImageRep) -> String { let k = Double(b.pixelsWide) / w.frame.width; var s = 0.0, n = 0.0; for dx in stride(from: -60.0, to: 60, by: 4) { let c = b.colorAt(x: Int((q[0] + dx) * k), y: Int(q[1] * k))!.usingColorSpace(.deviceRGB)!; s += Double(c.redComponent + c.greenComponent + c.blueComponent) / 3 * 255; n += 1 }; return String(format: "%.1f", s / n) }
                if let b = grab() { out.append("before " + lum(b)); try? b.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: Store.dir.path + "/f0.png")) }
                // 真实点击 + 整行分块比较
                w.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
                later(0.6) {
                    print("key", w.isKeyWindow); let sels = ["t2", "idea"]; var n = 0
                    func one() {
                        if n == sels.count { fflush(stdout); kill(getpid(), SIGKILL) }
                        let k = sels[n]; n += 1
                        a.web!.evaluateJavaScript("(()=>{const r=document.querySelector('[data-k=\(k)]').getBoundingClientRect();return [r.x,r.y,r.width,r.height]})()") { v, _ in
                            let r = v as! [Double], H = Double(w.contentView!.bounds.height), pt = NSPoint(x: r[0] + r[2] * 0.4, y: H - r[1] - min(r[3] * 0.5, 14))
                            let b0 = grab()!; var fs = [NSBitmapImageRep]()
                            for t in [NSEvent.EventType.leftMouseDown, .leftMouseUp] { w.sendEvent(NSEvent.mouseEvent(with: t, location: pt, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!) }
                            func px(_ b: NSBitmapImageRep, _ x: Double, _ y: Double) -> Double { let q = Double(b.pixelsWide) / w.frame.width; let c = b.colorAt(x: Int(x * q), y: Int(y * q))!.usingColorSpace(.deviceRGB)!; return Double(c.redComponent + c.greenComponent + c.blueComponent) / 3 * 255 }
                            var i = 0
                            func tick() { if let b = grab() { fs.append(b) }; i += 1; if i < 24 { later(0.008, tick); return }
                                for (a0, name) in [(0.1, "left"), (0.5, "mid"), (0.97, "spine")] { print(k, name, fs.map { f in var s = 0.0, m = 0.0; for dx in stride(from: -8.0, to: 8, by: 1) { for dy in stride(from: 4.0, to: min(r[3], 22) - 4, by: 3) { s += px(f, r[0] + r[2] * a0 + dx, r[1] + dy) - px(b0, r[0] + r[2] * a0 + dx, r[1] + dy); m += 1 } }; return String(format: "%.1f", s / m) }.joined(separator: " ")) }
                                later(0.5, one) }
                            tick()
                        }
                    }
                    one()
                }
            } } }
    }
    static func desk(_ a: App) {
        func later(_ s: Double, _ f: @escaping () -> Void) { DispatchQueue.main.asyncAfter(deadline: .now() + s, execute: f) }
        a.win!.orderOut(nil)
        print("level", a.desk.level.rawValue, "icons", CGWindowLevelForKey(.desktopIconWindow), "normal", NSWindow.Level.normal.rawValue, "size", a.desk.frame.size)
        a.menuNeedsUpdate(a.book.menu!); print(a.book.menu!.items.map { $0.isSeparatorItem ? "-" : $0.title + ($0.submenu.map { "(" + $0.items.map { $0.title + ($0.state == .on ? "✓" : "") }.joined(separator: ",") + ")" } ?? "") }.joined(separator: " | "))
        let r = a.book.bitmapImageRepForCachingDisplay(in: a.book.bounds)!; a.book.cacheDisplay(in: a.book.bounds, to: r); try? r.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: Store.dir.path + "/desk.png"))
        later(1.5) {
            a.desk.sendEvent(ev(a, .leftMouseDown, NSPoint(x: 100, y: 150))); a.desk.sendEvent(ev(a, .leftMouseUp, NSPoint(x: 100, y: 150)))
            later(2.8) { print("opened", a.win!.isVisible, "policy", NSApp.activationPolicy().rawValue, "win", a.win!.frame)
                a.web!.evaluateJavaScript("st.view+' '+st.date") { v, _ in print(v ?? "?")
                    let i = NSMenuItem(); i.tag = 1; a.pickCover(i)
                    later(1.5) { print("cover", a.book.cover, (try? String(contentsOf: Store.file, encoding: .utf8)) ?? "no file"); a.win!.performClose(nil)
                        later(1) { print("closed", !a.win!.isVisible, "policy", NSApp.activationPolicy().rawValue, "web kept", a.web != nil)
                            a.drop(); a.open(); later(3.5) { a.web!.evaluateJavaScript("st.view+' '+db.cover+' '+document.documentElement.dataset.cover") { v, _ in print("reopen", v ?? "?", a.win!.isVisible); let j = NSMenuItem(); j.tag = 440; a.size(j); later(1) { print("size", a.desk.frame.size); fflush(stdout); NSApp.terminate(nil) } } } } } } } }
    }
    static func start(_ a: App) {
        let env = ProcessInfo.processInfo.environment
        a.desk.setFrameOrigin(NSPoint(x: -3000, y: -3000))
        if let o = env["YULAN_OUT"] {
            NSApp.setActivationPolicy(.prohibited); a.desk.alphaValue = 0; a.desk.ignoresMouseEvents = true
            for k in ["cloud", "cloudSent", "cloudLast", "cloudFail", "cloudWarned"] { UserDefaults.standard.removeObject(forKey: k) }
            print("default", Cloud.on); Cloud.on = true
            do { for _ in 0..<2 { print("export", try Export.run(into: URL(fileURLWithPath: o)).lastPathComponent) } } catch { print("FAIL", error) }
            print("status0", Cloud.status); Cloud.q.sync { Cloud.now() }; print("status1", Cloud.status)
            // 本机的每日备份没了，云端的不能跟着没
            for u in Store.days().dropFirst(1) { try? Store.fm.removeItem(at: u) }
            Cloud.q.sync { Cloud.now() }
            a.menuNeedsUpdate(a.book.menu!); print(a.book.menu!.items.map { $0.isSeparatorItem ? "-" : $0.title + ($0.state == .on ? "✓" : "") }.joined(separator: " | "))
            let r = Cloud.root; try? Store.fm.moveItem(at: r, to: r.appendingPathExtension("off")); Cloud.q.sync { Cloud.now() }; print("offline", Cloud.status, Cloud.overdue())
            UserDefaults.standard.set(Date().addingTimeInterval(-4 * 86400), forKey: "cloudFail"); print("overdue", Cloud.overdue(), Cloud.overdue())
            try? Store.fm.moveItem(at: r.appendingPathExtension("off"), to: r); Cloud.q.sync { Cloud.now() }; print("back", Cloud.status)
            fflush(stdout); kill(getpid(), SIGKILL)
        }
        if env["YULAN_SWAP"] != nil { print("swap", a.swap(Store.days().last!)) }
        a.warm(); let w = a.window(); let on = env["YULAN_CAP"] != nil; if on, let s = NSScreen.main?.visibleFrame { w.setFrame(NSRect(x: s.minX + 40, y: s.minY + 10, width: 1340, height: 910), display: false) } else { w.setFrame(NSRect(x: -4000, y: 0, width: 1340, height: 910), display: false) }; w.contentView = a.web
        let sel = Selector(("_setWindowOcclusionDetectionEnabled:")); if a.web!.responds(to: sel) { let m = a.web!.method(for: sel); typealias F = @convention(c) (AnyObject, Selector, Bool) -> Void; unsafeBitCast(m, to: F.self)(a.web!, sel, false) }
        // 完全透明、不接鼠标、不进程序坞：测试时用户看不见也碰不到
        NSApp.setActivationPolicy(.prohibited); w.alphaValue = 0; w.ignoresMouseEvents = true; w.hasShadow = false; a.desk.alphaValue = 0; a.desk.ignoresMouseEvents = true; w.orderBack(nil)
        if env["YULAN_DESK"] != nil { desk(a); return }
        if env["YULAN_FLASH"] != nil { setbuf(stdout, nil); flash(a); return }
        setbuf(stdout, nil)
        guard let p = env["YULAN_JS"], let js = try? String(contentsOfFile: p, encoding: .utf8) else { return }
        func noOcc() { if let w = a.web { let q = NSSelectorFromString("_setWindowOcclusionDetectionEnabled:"); if w.responds(to: q) { typealias F = @convention(c) (AnyObject, Selector, Bool) -> Void; unsafeBitCast(w.method(for: q), to: F.self)(w, q, false); print("noocc") } } else { DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { noOcc() } } }
        noOcc()
        func wait() { if !a.ready { DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { wait() }; return }
            a.web!.callAsyncJavaScript(js, arguments: [:], in: nil, in: .page) { r in
                switch r { case .success(let v): print(v as? String ?? "\(v)"); case .failure(let e): print("FAIL js \(e)") }
                if let o = env["YULAN_CAP"] { typealias G = @convention(c) (CGRect, UInt32, UInt32, UInt32) -> Unmanaged<CGImage>?
                    let g = unsafeBitCast(dlsym(dlopen(nil, RTLD_NOW), "CGWindowListCreateImage"), to: G.self)
                    if let i = g(.null, 8, UInt32(w.windowNumber), 1)?.takeRetainedValue() { try? NSBitmapImageRep(cgImage: i).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: o)) } else { print("no cap") } }
                let c = WKSnapshotConfiguration(); a.web!.takeSnapshot(with: c) { i, _ in
                    if let o = env["YULAN_SHOT"], let t = i?.tiffRepresentation, let b = NSBitmapImageRep(data: t) { try? b.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: o)) }
                    fflush(stdout); if env["YULAN_CLOSE"] != nil { _ = a.windowShouldClose(w); DispatchQueue.main.asyncAfter(deadline: .now() + 1) { print("closed", !w.isVisible); fflush(stdout); kill(getpid(), SIGKILL) }; return }; if env["YULAN_KILL"] != nil { kill(getpid(), SIGKILL) }; NSApp.terminate(nil)
                } } }
        wait()
    }
}
#endif
