import AppKit
import Combine
import ServiceManagement
import SwiftUI
import GlyphsMCPInstallerCore

@MainActor
final class DesktopAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuDelegate, NSPopoverDelegate {
    private let initializationStartedAt = Date()
    private var firstPresentationRecorded = false
    let desktop = DesktopModel()
    let installer = InstallerViewModel()
    lazy var updates = DesktopUpdates(installationBusy: { [weak self] in self?.installer.operationsBusy == true })
    private var dashboard: NSWindow?
    private var welcome: NSWindow?
    private var settingsWindow: NSWindow?
    private var initialWelcome = false
    private var troubleshootingLogs: NSWindow?
    private var statusItem: NSStatusItem?
    private lazy var statusMenu = makeStatusMenu()
    private var menuBarGreetingTask: Task<Void, Never>?
    private var menuBarGreeting: NSPopover?
    private var menuBarGreetingClickMonitors: [Any] = []
    private enum StatusMenuRow: Int {
        case footprint = 110
        case mcp = 2, glyphs, tasks, notice, recovery, server, quit
    }
    private var taskObservation: AnyCancellable?
    private var taskMenuTracking: NSObjectProtocol?
    private var preferences: NSObjectProtocol?
    private var activityObservation: AnyCancellable?
    private var componentUpdateObservation: AnyCancellable?
    private var componentDialogObservers: [NSObjectProtocol] = []
    private var postUpdateBaseline: Int?
    private var postUpdateItems: [PostUpdateItem]?
    private var discoveringPostUpdate = false
    private var postUpdateDiscoveryFailed = false
    private var postUpdateSheet: NSWindow?
    private var desktopBuild: Int {
        Int(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "") ?? 0
    }
    private var menuImages: [Bool: NSImage] = [:]
    private weak var activityDot: DesktopActivityDot?

    func applicationDidFinishLaunching(_ notification: Notification) {
        _ = updates
        componentUpdateObservation = installer.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.presentComponentUpdateReminder() }
        }
        for name in [NSWindow.didBecomeKeyNotification, NSWindow.didEndSheetNotification,
                     NSApplication.didBecomeActiveNotification] {
            componentDialogObservers.append(NotificationCenter.default.addObserver(forName: name,
                object: nil, queue: .main) { [weak self] _ in
                    Task { @MainActor in self?.presentComponentUpdateReminder() }
                })
        }
        installer.stopServiceBeforeQuit = { [weak self] in try await self?.desktop.stopForInstallation() }
        installer.pauseServiceForPostUpdate = { [weak self] in try await self?.desktop.stopForInstallation(restoreAfterUpdate: true) }
        installer.restoreServiceAfterPostUpdate = { [weak self] in try await self?.desktop.restoreServiceAfterPostUpdate() }
        installer.showTroubleshootingLogs = { [weak self] in self?.showTroubleshootingLogs() }
        updateMenuBar()
        taskObservation = desktop.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async {
                self?.updateTaskMenuBadge()
                self?.updateStatusMenu()
                self?.presentComponentUpdateReminder()
            }
        }
        taskMenuTracking = NotificationCenter.default.addObserver(forName: NSMenu.didBeginTrackingNotification,
            object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor in self?.updateTaskMenuBadge() }
            }
        activityObservation = Publishers.CombineLatest3(desktop.$status, desktop.$stale, desktop.$serviceRunning)
            .map { status, stale, running in status?.showsActivityDot(stale: stale, running: running) == true }
            .removeDuplicates()
            .sink { [weak self] active in self?.updateMenuActivity(active) }
        preferences = NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.updateMenuBar() }
        }
        desktop.onWelcome = { [weak self] in self?.showWelcome() }
        let event = NSAppleEventManager.shared().currentAppleEvent
        let login = event?.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue == OSType(keyAELaunchedAsLogInItem)
        let defaults = UserDefaults.standard
        let olderInstallation = desktop.installation.version.map {
            $0.compare(installer.projectVersion, options: .numeric) == .orderedAscending
        } ?? false
        postUpdateBaseline = PostUpdateOffer.register(build: desktopBuild,
            returningUser: defaults.bool(forKey: DesktopLaunchPolicy.welcomeCompletedKey) || olderInstallation,
            defaults: defaults)
        if DesktopLaunchPolicy.shouldOfferMenuBarGreeting(loginLaunch: login, defaults: defaults) {
            scheduleMenuBarGreeting()
        } else if DesktopLaunchPolicy.showsWelcome(loginLaunch: login, defaults: defaults) {
            initialWelcome = true
            showWelcome()
        } else if DesktopLaunchPolicy.showsDashboard(loginLaunch: login) { showDashboard() }
        // Discovery begins after presentation, never in the delegate's initializer.
        Task { @MainActor [weak self] in self?.installer.refresh(resetFailures: true) }
        Task { @MainActor [weak self] in
            guard let self else { return }
            do { try await desktop.restoreServiceAfterPostUpdate() }
            catch { installer.notice = .failure(error.presentationDescription()) }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        dismissMenuBarGreeting()
        if initialWelcome { showWelcome() } else { showDashboard() }
        return true
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        installer.operationsBusy ? .terminateCancel : .terminateNow
    }
    func applicationWillTerminate(_ notification: Notification) {
        dismissMenuBarGreeting()
        desktop.setVisible("statusMenu", false); desktop.setDashboardVisible(false)
        desktop.setMenuBarVisible(false)
        if let item = statusItem { NSStatusBar.system.removeStatusItem(item) }
        // Sidecar startup is a separate preference; quitting this interface does
        // not send a service stop request.
    }

    @objc func showTasks() {
        desktop.requestTasks()
        showDashboard()
    }

    private var activeTaskBadge: NSMenuItemBadge? {
        let count = desktop.activeTasks.count
        return count > 0 ? NSMenuItemBadge(count: count) : nil
    }

    private func taskMenuItem() -> NSMenuItem {
        let item = NSMenuItem(title: NSLocalizedString("Show Tasks", comment: "Task navigation"), action: #selector(showTasks), keyEquivalent: "")
        item.target = self
        item.badge = activeTaskBadge
        return item
    }
    private func updateTaskMenuBadge() {
        // SwiftUI owns and can rebuild its commands. Find the current menu item
        // rather than retaining an item from an earlier menu generation.
        guard let menu = NSApp.mainMenu?.items.first?.submenu,
              let item = menu.items.first(where: { $0.title == NSLocalizedString("Show Tasks", comment: "Task navigation") }) else { return }
        item.badge = activeTaskBadge
    }
    func applicationDockMenu(_ sender: NSApplication) -> NSMenu? {
        let menu = NSMenu()
        menu.addItem(taskMenuItem())
        let open = NSMenuItem(title: NSLocalizedString("Show Window", comment: "Dock navigation"), action: #selector(openDashboardFromMenu), keyEquivalent: "")
        open.target = self; menu.addItem(open)
        return menu
    }
    @objc private func openDashboardFromMenu() { showDashboard() }

    func showDashboard() {
        statusMenu.cancelTracking()
        if dashboard == nil {
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0,
                width: DesktopDashboardLayout.initialWidth, height: DesktopDashboardLayout.initialHeight),
                styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
            if #available(macOS 26.0, *) {
                window.styleMask.insert(.fullSizeContentView)
                window.titlebarAppearsTransparent = true
            }
            window.title = DesktopIdentity.applicationTitle
            window.identifier = NSUserInterfaceItemIdentifier("glyphs-mcp-dashboard")
            window.setFrameAutosaveName("Glyphs MCP Dashboard")
            window.contentMinSize = NSSize(width: DesktopDashboardLayout.minimumWidth,
                                           height: DesktopDashboardLayout.minimumHeight)
            window.isReleasedWhenClosed = false; window.delegate = self
            window.contentViewController = NSHostingController(rootView: ContentView().environmentObject(installer).environmentObject(desktop).desktopDesign())
            window.titlebarSeparatorStyle = .none
            if #available(macOS 26.0, *) {
                addDashboardActions(to: window)
            }
            window.center(); dashboard = window
        }
        NSApp.setActivationPolicy(.regular)
        dashboard?.deminiaturize(nil); dashboard?.makeKeyAndOrderFront(nil)
        recordFirstPresentation("Dashboard presentation")
        NSApp.activate(ignoringOtherApps: true)
        desktop.setDashboardVisible(true)
        presentComponentUpdateReminder()
    }

    @available(macOS 26.0, *)
    private func addDashboardActions(to window: NSWindow) {
        let accessory = NSTitlebarAccessoryViewController()
        accessory.layoutAttribute = .trailing
        let actions = DesktopDashboardActions()
            .environmentObject(installer)
            .environmentObject(desktop)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { [weak accessory] width in
                guard let view = accessory?.view, width > 0, view.frame.width != width else { return }
                view.setFrameSize(NSSize(width: width, height: view.frame.height))
            }
        let hostingView = NSHostingView(rootView: actions)
        hostingView.setFrameSize(hostingView.fittingSize)
        accessory.view = hostingView
        window.addTitlebarAccessoryViewController(accessory)
    }

    private func presentComponentUpdateReminder() {
        guard !postUpdateDiscoveryFailed, let baseline = postUpdateBaseline, let dashboard, dashboard.isKeyWindow,
              !initialWelcome, welcome?.isVisible != true, NSApp.isActive,
              !installer.operationsBusy, installer.postUpdateDiscoveryReady, !desktop.controlling,
              postUpdateSheet == nil, NSApp.modalWindow == nil,
              !NSApp.windows.contains(where: { $0.attachedSheet != nil }) else { return }
        if let items = postUpdateItems {
            PostUpdateOffer.consume(build: desktopBuild, defaults: .standard)
            postUpdateBaseline = nil
            postUpdateItems = nil
            guard !items.isEmpty else { return }
            let sheet = NSWindow(contentRect: NSRect(origin: .zero, size: DesktopPostUpdateWizard.size),
                                 styleMask: [.titled], backing: .buffered, defer: false)
            sheet.titleVisibility = .hidden
            sheet.isReleasedWhenClosed = false
            sheet.contentViewController = NSHostingController(rootView: DesktopPostUpdateWizard(
                installer: installer, items: items, finish: { [weak self, weak sheet] showSetup in
                    guard let self, let sheet else { return }
                    dashboard.endSheet(sheet)
                    if showSetup { desktop.requestSetup() }
                    Task {
                        do { try await self.desktop.restoreServiceAfterPostUpdate() }
                        catch { self.installer.notice = .failure(error.presentationDescription()) }
                    }
                }).desktopDesign())
            postUpdateSheet = sheet
            dashboard.beginSheet(sheet) { [weak self] _ in
                self?.postUpdateSheet = nil
            }
        } else if !discoveringPostUpdate {
            discoveringPostUpdate = true
            let build = desktopBuild
            Task { [weak self] in
                guard let self else { return }
                do {
                    postUpdateItems = try await installer.discoverPostUpdate(after: baseline, through: build)
                    discoveringPostUpdate = false
                    presentComponentUpdateReminder()
                } catch {
                    discoveringPostUpdate = false
                    postUpdateDiscoveryFailed = true
                    NSLog("Could not check post-update changes: %@", error.localizedDescription)
                }
            }
        }
    }

    private func recordFirstPresentation(_ name: String) {
        guard !firstPresentationRecorded else { return }
        firstPresentationRecorded = true
        installer.recordPresentation(name, since: initializationStartedAt)
    }

    @objc func showSettings() {
        statusMenu.cancelTracking()
        if settingsWindow == nil {
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 532, height: 740),
                styleMask: [.titled, .closable], backing: .buffered, defer: false)
            window.title = NSLocalizedString("Settings…", comment: "Settings window title")
            window.identifier = NSUserInterfaceItemIdentifier("glyphs-mcp-settings")
            window.isReleasedWhenClosed = false
            window.contentViewController = NSHostingController(rootView:
                DesktopSettings(updates: updates).environmentObject(desktop)
                    .desktopDesign().frame(height: 740))
            window.center()
            settingsWindow = window
        } else {
            Task { await desktop.refresh() }
        }
        NSApp.setActivationPolicy(.regular)
        settingsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func showWelcome() {
        statusMenu.cancelTracking()
        if welcome == nil {
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 600, height: 640),
                styleMask: [.titled, .closable], backing: .buffered, defer: false)
            window.title = NSLocalizedString("Welcome & Support", comment: "Welcome window title")
            window.titleVisibility = .hidden
            window.titlebarAppearsTransparent = true
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.center(); welcome = window
        }
        // A new root resets slide navigation on manual replay.
        welcome?.contentViewController = NSHostingController(rootView: DesktopWelcomeView(
            startSetup: { [weak self] in self?.finishWelcome() })
            .safeAreaInset(edge: .top) { DesktopInitializationStatus().environmentObject(installer) }
            .desktopDesign())
        NSApp.setActivationPolicy(.regular)
        welcome?.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
        recordFirstPresentation("Welcome presentation")
        // Desktop presentation is manual and never changes the bridge's
        // first-successful-display preference.
    }

    private func finishWelcome() {
        DesktopLaunchPolicy.completeWelcome(defaults: .standard)
        initialWelcome = false
        welcome?.close()
        desktop.requestSetup()
        showDashboard()
    }

    func showTroubleshootingLogs() {
        if troubleshootingLogs == nil {
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 980, height: 620),
                styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
            window.title = NSLocalizedString("Glyphs MCP Logs", comment: "Troubleshooting log window title")
            window.identifier = NSUserInterfaceItemIdentifier("glyphs-mcp-logs")
            window.setFrameAutosaveName("Glyphs MCP Logs")
            window.contentMinSize = NSSize(width: 760, height: 480)
            window.isReleasedWhenClosed = false
            window.contentViewController = NSHostingController(rootView:
                TroubleshootingLogView().environmentObject(installer).environmentObject(desktop).desktopDesign())
            window.center()
            troubleshootingLogs = window
        }
        troubleshootingLogs?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func updateMenuBar() {
        let visible = DesktopLaunchPolicy.showsMenuBar(defaults: .standard)
        if visible && statusItem == nil {
            let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
            if let logo = NSImage(named: "GlyphsMCPMenu") {
                menuImages = [false: DesktopMenuImage.make(logo: logo, active: false),
                              true: DesktopMenuImage.make(logo: logo, active: true)]
            }
            item.button?.setAccessibilityLabel(NSLocalizedString("Glyphs MCP — server status", comment: "Menu bar accessibility label"))
            item.menu = statusMenu
            if let button = item.button {
                let dot = DesktopActivityDot(frame: .zero)
                dot.translatesAutoresizingMaskIntoConstraints = false
                dot.setAccessibilityElement(false)
                button.addSubview(dot)
                NSLayoutConstraint.activate([
                    dot.widthAnchor.constraint(equalToConstant: 4),
                    dot.heightAnchor.constraint(equalToConstant: 4),
                    dot.centerXAnchor.constraint(equalTo: button.centerXAnchor, constant: 10),
                    dot.centerYAnchor.constraint(equalTo: button.centerYAnchor),
                ])
                activityDot = dot
            }
            statusItem = item
            updateMenuActivity(desktop.showsActivityDot)
        } else if !visible, let item = statusItem {
            dismissMenuBarGreeting()
            statusMenu.cancelTracking()
            NSStatusBar.system.removeStatusItem(item); statusItem = nil
            NSApp.setActivationPolicy(.regular)
        }
        desktop.setMenuBarVisible(visible)
    }

    private func scheduleMenuBarGreeting() {
        menuBarGreetingTask = Task { [weak self] in
            // Status items can take a turn to appear, or be hidden by the active app's menu.
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(750))
                guard !Task.isCancelled, self?.showMenuBarGreetingIfVisible() == false else { return }
            }
        }
    }

    private func showMenuBarGreetingIfVisible() -> Bool {
        guard let item = statusItem, item.isVisible,
              let button = item.button, let window = button.window,
              window.isVisible, window.occlusionState.contains(.visible),
              !button.visibleRect.isEmpty,
              window.screen?.frame.contains(window.convertToScreen(button.convert(button.bounds, to: nil))) == true
        else { return false }

        let label = NSTextField(labelWithString: NSLocalizedString("Hello, I am here.", comment: "First-launch menu bar greeting"))
        label.sizeToFit()
        label.setFrameOrigin(NSPoint(x: 12, y: 10))
        let content = NSViewController()
        content.view = NSView(frame: label.frame.insetBy(dx: -12, dy: -10))
        content.view.addSubview(label)

        let popover = NSPopover()
        popover.behavior = .applicationDefined
        popover.animates = false
        popover.contentViewController = content
        popover.contentSize = content.view.frame.size
        popover.delegate = self
        menuBarGreeting = popover
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: button.isFlipped ? .maxY : .minY)
        return popover.isShown
    }

    private func dismissMenuBarGreeting() {
        menuBarGreetingTask?.cancel()
        menuBarGreetingTask = nil
        menuBarGreeting?.close()
        menuBarGreeting = nil
    }

    func popoverDidShow(_ notification: Notification) {
        guard let popover = notification.object as? NSPopover, popover === menuBarGreeting else { return }
        menuBarGreetingTask = nil
        DesktopLaunchPolicy.recordMenuBarGreetingShown(defaults: .standard)

        // A click in the already-active app must dismiss the bubble and still reach that app.
        let mouseDown: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        let dismissOutside: (NSEvent) -> Void = { [weak self, weak popover] event in
            guard let self, let popover, popover === self.menuBarGreeting,
                  let window = popover.contentViewController?.view.window,
                  event.window !== window else { return }
            self.dismissMenuBarGreeting()
        }
        menuBarGreetingClickMonitors = [
            NSEvent.addGlobalMonitorForEvents(matching: mouseDown, handler: dismissOutside),
            NSEvent.addLocalMonitorForEvents(matching: mouseDown) { event in
                dismissOutside(event)
                return event
            },
        ].compactMap { $0 }
    }

    func popoverDidClose(_ notification: Notification) {
        guard let popover = notification.object as? NSPopover, popover === menuBarGreeting else { return }
        menuBarGreetingClickMonitors.forEach(NSEvent.removeMonitor)
        menuBarGreetingClickMonitors.removeAll()
        menuBarGreeting = nil
    }

    private func updateMenuActivity(_ active: Bool) {
        statusItem?.button?.image = menuImages[active]
        activityDot?.isHidden = !active
        statusItem?.button?.toolTip = NSLocalizedString(active ? "Glyphs MCP — task in progress" : "Glyphs MCP — open server status", comment: "Menu bar tooltip")
        statusItem?.button?.setAccessibilityValue(NSLocalizedString(active ? "Task in progress" : "No activity indicated", comment: "Menu bar activity"))
    }

    private func makeStatusMenu() -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.delegate = self
        func action(_ title: String, _ selector: Selector, symbol: String,
                    row: StatusMenuRow? = nil, key: String = "") {
            let item = NSMenuItem(title: NSLocalizedString(title, comment: "Status menu action"),
                                  action: selector, keyEquivalent: key)
            item.target = self
            item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
            if let row { item.tag = row.rawValue }
            menu.addItem(item)
        }
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        menu.addItem(.sectionHeader(title: "Glyphs MCP \(version)".trimmingCharacters(in: .whitespaces)))
        for row in [StatusMenuRow.mcp, .glyphs, .footprint] {
            let item = NSMenuItem(title: "", action: nil, keyEquivalent: "")
            item.tag = row.rawValue
            item.isEnabled = false
            menu.addItem(item)
        }
        action("Copy Health Report", #selector(copyHealthReportFromMenu), symbol: "doc.on.doc")
        menu.addItem(.separator())
        let tasks = taskMenuItem()
        tasks.tag = StatusMenuRow.tasks.rawValue
        tasks.image = NSImage(systemSymbolName: "list.bullet", accessibilityDescription: nil)
        menu.addItem(tasks)
        let notice = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        notice.tag = StatusMenuRow.notice.rawValue
        notice.isEnabled = false
        menu.addItem(notice)
        action("Check Glyphs in Setup", #selector(openSetupFromMenu), symbol: "exclamationmark.triangle", row: .recovery)
        menu.addItem(.separator())
        action("Stop Server", #selector(toggleServerFromMenu), symbol: "stop.circle", row: .server)
        action("Open Glyphs MCP", #selector(openDashboardFromMenu), symbol: "macwindow")
        menu.addItem(.separator())
        action("Settings…", #selector(showSettings), symbol: "gearshape", key: ",")
        action("Welcome & Support", #selector(showWelcome), symbol: "heart.circle")
        action("Quit Glyphs MCP", #selector(quitFromMenu), symbol: "power", row: .quit, key: "q")
        return menu
    }

    private func updateStatusMenu() {
        func item(_ row: StatusMenuRow) -> NSMenuItem? { statusMenu.item(withTag: row.rawValue) }
        func localized(_ text: String) -> String { NSLocalizedString(text, comment: "Server status") }
        func statusImage(_ symbol: String, color: NSColor) -> NSImage? {
            let configuration = NSImage.SymbolConfiguration(paletteColors: [color])
            let image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?
                .withSymbolConfiguration(configuration)
            image?.isTemplate = false
            return image
        }
        let connected = desktop.serviceRunning == true && !desktop.stale
        item(.mcp)?.title = AppLocalization.format("MCP: %@", localized(connected ? "Connected" : desktop.serviceRunning == false ? "Stopped" : "Unavailable"))
        item(.glyphs)?.title = AppLocalization.format("Glyphs 4: %@", localized(desktop.glyphsRunning ? "Running" : "Not running"))
        for (row, available) in [(StatusMenuRow.mcp, connected), (.glyphs, desktop.glyphsRunning)] {
            item(row)?.image = statusImage("circle.fill", color: available ? .systemGreen : .secondaryLabelColor)
        }
        let report = desktop.healthReport
        let health = report.stale ? nil : report.availableHealth
        let paused = report.hasSevereDelay || health?.state == "paused"
        let footprint = report.footprintIndicator
        if paused {
            item(.footprint)?.title = localized("New heavy work paused")
            let critical = report.hasSevereDelay || report.pressureValue == "critical"
            item(.footprint)?.image = statusImage("circle.fill", color: critical ? .systemRed : .systemOrange)
        } else if let footprint {
            item(.footprint)?.title = localized(footprint.title)
            item(.footprint)?.image = statusImage("circle.fill", color: footprint.color)
        } else {
            item(.footprint)?.title = localized(health?.readinessTitle ?? report.statusTitle)
            item(.footprint)?.image = statusImage("circle.fill", color: .secondaryLabelColor)
        }
        item(.tasks)?.badge = activeTaskBadge
        item(.notice)?.title = AppLocalization.text(desktop.notice)
        item(.notice)?.isHidden = desktop.notice.isEmpty
        item(.recovery)?.isHidden = !desktop.needsGlyphsRecovery
        let starts = desktop.serviceRunning == false
        item(.server)?.title = localized(desktop.controlProgress ?? (starts ? "Start Server" : "Stop Server"))
        item(.server)?.image = NSImage(systemSymbolName: starts ? "play.circle" : "stop.circle", accessibilityDescription: nil)
        item(.server)?.isEnabled = desktop.canChangeSettings
        item(.server)?.toolTip = localized(desktop.status?.isBusy == true
            ? "Wait for the current operation to finish." : "Start or stop the MCP server.")
        item(.quit)?.toolTip = localized(desktop.serviceRunning == true
            ? "Quit the desktop app. The MCP server keeps running." : "Quit the desktop app.")
    }

    func menuWillOpen(_ menu: NSMenu) {
        guard menu === statusMenu else { return }
        dismissMenuBarGreeting()
        updateStatusMenu()
        desktop.setVisible("statusMenu", true)
    }
    func menuDidClose(_ menu: NSMenu) {
        guard menu === statusMenu else { return }
        desktop.setVisible("statusMenu", false)
    }
    @objc private func openSetupFromMenu() { desktop.requestSetup(); showDashboard() }
    @objc private func copyHealthReportFromMenu() { desktop.healthReport.copyToPasteboard() }
    @objc private func toggleServerFromMenu() {
        guard desktop.canChangeSettings else { return }
        desktop.control(desktop.serviceRunning == false ? "start" : "stop")
    }
    @objc private func quitFromMenu() { NSApp.terminate(nil) }
    func windowWillClose(_ notification: Notification) {
        if notification.object as? NSWindow === welcome {
            DesktopLaunchPolicy.completeWelcome(defaults: .standard)
            if initialWelcome {
                initialWelcome = false
                showDashboard()
            }
            return
        }
        guard notification.object as? NSWindow === dashboard else { return }
        desktop.setDashboardVisible(false)
        if statusItem != nil { NSApp.setActivationPolicy(.accessory) }
    }
    func windowDidMiniaturize(_ notification: Notification) { desktop.setDashboardVisible(false) }
    func windowDidDeminiaturize(_ notification: Notification) { desktop.setDashboardVisible(true) }
    func windowDidChangeOcclusionState(_ notification: Notification) {
        desktop.setDashboardVisible(dashboard?.isVisible == true && dashboard?.occlusionState.contains(.visible) == true)
    }
}

struct DesktopSettings: View {
    @EnvironmentObject private var desktop: DesktopModel
    @ObservedObject var updates: DesktopUpdates
    @AppStorage(DesktopIdentity.showMenuBarKey) private var showMenuBar = true
    @State private var loginEnabled = SMAppService.mainApp.status == .enabled
    @State private var loginError = ""
    @State private var portDraft: String?
    @State private var taskExpiryDays = 1
    @State private var taskExpiryError = ""
    @State private var fontWarningThreshold = 8
    @State private var fontWarningEnabled = false
    @State private var healthPolicyError = ""
    private var configuredPort: String { String(desktop.installation.port) }

    var body: some View {
        Form {
            Section("Desktop") {
                Toggle("Show Glyphs MCP in the menu bar", isOn: $showMenuBar)
                Toggle("Open Glyphs MCP at login", isOn: Binding(get: { loginEnabled }, set: setLogin))
                if showMenuBar { Text("At login, open in the menu bar without showing the main window.").font(.caption).foregroundStyle(.secondary) }
                if !loginError.isEmpty { Text(LocalizedStringKey(loginError)).foregroundStyle(.secondary) }
            }
            Section("MCP Server") {
                Toggle("Start the MCP server at login", isOn: Binding(get: { desktop.installation.autoStart }, set: { desktop.control($0 ? "auto-on" : "auto-off") }))
                    .disabled(desktop.controlling || !desktop.installation.hasServer)
                HStack {
                    TextField("MCP port", text: Binding(
                        get: { portDraft ?? configuredPort },
                        set: { portDraft = $0 == configuredPort ? nil : $0 }
                    )).frame(width: 160)
                    Button("Apply Port") { desktop.control("port", value: portDraft ?? configuredPort) }
                        .disabled(!desktop.canChangeSettings)
                }
                Text("Finish the current font task before changing the MCP port. Update your AI connections to use the new port.").font(.caption).foregroundStyle(.secondary)
                if !desktop.notice.isEmpty { Text(desktop.notice).font(.callout).foregroundStyle(.secondary) }
            }
            Section("Application updates") {
                Toggle("Automatically check for updates", isOn: Binding(get: { updates.automaticChecks }, set: { updates.automaticChecks = $0 }))
                Text("Choose when to install app updates. Manage Glyphs components and agent connections in Setup.").font(.caption).foregroundStyle(.secondary)
                Button("Check for Updates…", action: updates.check).disabled(!updates.canCheck)
                if !updates.message.isEmpty { Text(updates.message).font(.caption).foregroundStyle(.secondary) }
            }
            Section("Glyphs Health") {
                Toggle("Warn about open-font count", isOn: Binding(
                    get: { fontWarningEnabled },
                    set: { setFontWarningThreshold($0 ? fontWarningThreshold : nil) }
                ))
                Stepper("Warn at \(fontWarningThreshold) open fonts", value: Binding(
                    get: { fontWarningThreshold }, set: { setFontWarningThreshold($0) }), in: 1...128)
                    .disabled(!fontWarningEnabled)
                Text("Use an open-font warning if it helps with your workflow. macOS reports system memory pressure separately.")
                    .font(.caption).foregroundStyle(.secondary)
                if !healthPolicyError.isEmpty { Text(healthPolicyError).font(.caption).foregroundStyle(.secondary) }
            }
            Section("Tasks") {
                Picker("Expire inactive tasks after", selection: Binding(get: { taskExpiryDays }, set: setTaskExpiry)) {
                    Text("1 day").tag(1)
                    Text("7 days").tag(7)
                    Text("30 days").tag(30)
                    Text("90 days").tag(90)
                    if ![1, 7, 30, 90].contains(taskExpiryDays) { Text("\(taskExpiryDays) days").tag(taskExpiryDays) }
                }
                Text("Inactive tasks move to Finished as Expired. Work in progress and available recovery are kept. History and diagnostics remain available.")
                    .font(.caption).foregroundStyle(.secondary)
                if !taskExpiryError.isEmpty { Text(taskExpiryError).font(.caption).foregroundStyle(.secondary) }
            }
        }.formStyle(.grouped).frame(width: 500).padding()
        .onAppear {
            do { taskExpiryDays = try DesktopTaskExpiryPolicy.read(under: desktop.installation.root).inactivityDays }
            catch { taskExpiryError = error.presentationDescription() }
            do {
                let policy = try DesktopGlyphsHealthPolicy.read(under: desktop.installation.root)
                fontWarningEnabled = policy.fontWarningThreshold != nil
                if let threshold = policy.fontWarningThreshold { fontWarningThreshold = threshold }
            }
            catch { healthPolicyError = error.presentationDescription() }
        }
        .onChange(of: desktop.installation.port) { _, port in
            if let portDraft, Int(portDraft) == port { self.portDraft = nil }
        }
        .task { await desktop.refresh() }
    }
    private func setLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            loginEnabled = SMAppService.mainApp.status == .enabled
            loginError = SMAppService.mainApp.status == .requiresApproval ? "Allow Glyphs MCP in System Settings → Login Items." : ""
        } catch { loginError = error.presentationDescription() }
    }
    private func setTaskExpiry(_ days: Int) {
        do {
            try DesktopTaskExpiryPolicy(inactivityDays: days).write(under: desktop.installation.root)
            taskExpiryDays = days
            taskExpiryError = ""
        } catch { taskExpiryError = error.presentationDescription() }
    }
    private func setFontWarningThreshold(_ count: Int?) {
        do {
            try DesktopGlyphsHealthPolicy(fontWarningThreshold: count).write(under: desktop.installation.root)
            fontWarningEnabled = count != nil
            if let count { fontWarningThreshold = count }
            healthPolicyError = ""
        } catch { healthPolicyError = error.presentationDescription() }
    }
}
