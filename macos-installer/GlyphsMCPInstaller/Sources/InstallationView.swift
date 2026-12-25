import AppKit
import CryptoKit
import SwiftUI
import GlyphsMCPInstallerCore

struct InstallationView: View {
    enum Section { case overview, companions, agents }
    var section: Section = .overview
    @EnvironmentObject private var model: InstallerViewModel
    @State private var pendingRemoval: RemovalTarget?
    @State private var showingBeztraceSetup = false

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            if section == .overview { setupActions }
            if !model.message.isEmpty { setupNotice }
            if section != .agents { components }
            if section != .companions { connections }
            if section != .agents && !model.inspectorInstructions.isEmpty {
                Text(model.inspectorInstructions).font(.callout).foregroundStyle(.secondary)
            }
        }
        .confirmationDialog(
            pendingRemoval?.title ?? "Uninstall item?",
            isPresented: Binding(
                get: { pendingRemoval != nil },
                set: { if !$0 { pendingRemoval = nil } }
            ),
            titleVisibility: .visible,
            presenting: pendingRemoval
        ) { target in
            Button("Uninstall", role: .destructive) {
                pendingRemoval = nil
                switch target.kind {
                case .component(let id): model.removeComponent(id)
                case .connector(let client): model.removeConnector(client)
                }
            }
            Button("Cancel", role: .cancel) { pendingRemoval = nil }
        } message: { target in
            Text(LocalizedStringKey(target.message))
        }
        .onAppear { model.refreshOptionalTools() }
        .sheet(isPresented: $showingBeztraceSetup) {
            BeztraceSetupView()
        }
    }

    private var setupActions: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Glyphs components and agent connections")
                    .font(.title3.weight(.semibold))
                Text("Install the bundled Glyphs components and configure agent connections.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            Spacer()
            DesktopActionButton(title: model.bulkActionTitle, symbol: "arrow.down.to.line", emphasis: .primary, action: model.installAll)
                .disabled(!model.canRunBulkAction)
                .keyboardShortcut(.defaultAction)
        }
    }

    @ViewBuilder private var setupNotice: some View {
        Label(model.message, systemImage: model.notice.isFailure ? "exclamationmark.triangle" : "info.circle")
            .font(.callout)
            .foregroundStyle(model.notice.isFailure ? Color.orange : Color.secondary)
            .textSelection(.enabled)
    }

    private var components: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Components").font(.title3.bold())
            SetupCardGrid {
                ForEach(DesktopComponent.all.filter { section != .companions || $0.id != "mcp" }) { component in
                    ComponentSetupCard(
                        component: component,
                        state: model.state(for: component),
                        updateStatus: model.componentUpdates[component.id],
                        disabled: !model.canChangeComponents,
                        pythonReady: model.canInstallComponents,
                        install: { model.installComponent(component.id) },
                        update: { model.updateComponent(component.id) },
                        remove: { pendingRemoval = .component(component) },
                        retry: { model.retryComponent(component.id) }
                    )
                }
            }
            Text("Optional plugins").font(.title3.bold())
            SetupCardGrid {
                BeztraceSetupCard { showingBeztraceSetup = true }
                IncrementalWebfontsCard()
            }
        }
    }

    private var connections: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Connections").font(.title3.bold())
                Text(section == .overview ? LocalizedStringKey("Install All includes Antigravity when the App or IDE is installed.") : LocalizedStringKey("Choose Install or Update for the agent you want to connect."))
                    .font(.callout).foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 4) {
                Toggle("Include Glyphs MCP development skills", isOn: $model.includeDevelopmentSkills)
                    .toggleStyle(.checkbox)
                    .disabled(model.operationsBusy)
                Text("Add skills for creating Glyphs scripts, plugins and releases to Codex, Claude Code and Antigravity during setup. Existing development skills are kept.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            SetupCardGrid {
                ForEach(model.visibleConnectors) { client in
                    ConnectorSetupCard(
                        information: model.connectorInformation[client],
                        client: client,
                        state: model.state(for: client),
                        detected: model.detectedClients.contains(client),
                        version: client == .antigravity ? nil : model.connectorVersions[client],
                        guidance: model.connectorGuidance(client),
                        logoAsset: model.connectorLogoAsset(client),
                        antigravityConnection: client == .antigravity ? model.antigravityConnectionStatus : nil,
                        antigravitySkills: client == .antigravity ? model.antigravitySkillsStatus : nil,
                        canRemovePartial: client == .antigravity && model.antigravityHasOwnership,
                        disabled: model.operationsBusy,
                        install: { model.installConnector(client) },
                        update: { model.updateConnector(client) },
                        remove: { pendingRemoval = .connector(client) },
                        retry: { model.retryConnector(client) }
                    )
                    .id(client)
                }
            }
        }
    }
}

// Measure each adaptive row before placing cards so shorter content fills its row.
struct SetupCardGrid: Layout {
    private let minimumWidth: CGFloat = 230
    private let spacing: CGFloat = 16

    private func metrics(width: CGFloat?, subviews: Subviews) -> (width: CGFloat, columns: Int, cardWidth: CGFloat, heights: [CGFloat]) {
        let width = max(0, width.flatMap { $0.isFinite ? $0 : nil } ?? minimumWidth)
        let columns = max(1, Int((width + spacing) / (minimumWidth + spacing)))
        let cardWidth = max(0, (width - CGFloat(columns - 1) * spacing) / CGFloat(columns))
        var heights: [CGFloat] = []
        for index in subviews.indices {
            let height = subviews[index].sizeThatFits(ProposedViewSize(width: cardWidth, height: nil)).height
            if index % columns == 0 { heights.append(height) }
            else { heights[heights.count - 1] = max(heights[heights.count - 1], height) }
        }
        return (width, columns, cardWidth, heights)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let grid = metrics(width: proposal.width, subviews: subviews)
        return CGSize(width: grid.width,
                      height: grid.heights.reduce(0, +) + CGFloat(max(0, grid.heights.count - 1)) * spacing)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let grid = metrics(width: bounds.width, subviews: subviews)
        var y = bounds.minY
        for index in subviews.indices {
            let column = index % grid.columns
            let row = index / grid.columns
            if column == 0 && row > 0 { y += grid.heights[row - 1] + spacing }
            subviews[index].place(at: CGPoint(x: bounds.minX + CGFloat(column) * (grid.cardWidth + spacing), y: y),
                                  anchor: .topLeading,
                                  proposal: ProposedViewSize(width: grid.cardWidth, height: grid.heights[row]))
        }
    }
}

private struct ComponentSetupCard: View {
    let component: DesktopComponent
    let state: SetupItemState
    let updateStatus: ComponentUpdateStatus?
    let disabled: Bool
    let pythonReady: Bool
    let install: () -> Void
    let update: () -> Void
    let remove: () -> Void
    let retry: () -> Void

    var body: some View {
        DesktopCatalogCard {
            componentPreview
        } title: {
            Text(component.title).font(.headline)
        } detail: {
            Text(LocalizedStringKey(component.detail))
        } status: {
            VStack(alignment: .leading, spacing: 5) {
                if state == .installed && updateStatus == .updateAvailable {
                    DesktopStatus(title: "Update available", tone: .attention, symbol: "arrow.clockwise")
                } else {
                    SetupStatus(state: state)
                }
                if updateStatus == .unableToVerify {
                    Text("Unable to verify component version").font(.caption).foregroundStyle(.secondary)
                }
            }
        } actions: {
            SetupCardActions(state: state, disabled: disabled, canInstall: pythonReady,
                updateAvailable: updateStatus == .updateAvailable, install: install, update: update, remove: remove, retry: retry)
        } footer: {
            DesktopTextLink("Documentation", destination: component.documentation).font(.caption)
                .accessibilityLabel("\(component.title) documentation")
        }
    }

    @ViewBuilder private var componentPreview: some View {
        if let image = NSImage(named: component.previewAsset) {
            Image(nsImage: image).resizable().interpolation(.high).scaledToFill()
        } else if component.id == "mcp" {
            Image(nsImage: NSApp.applicationIconImage).resizable().interpolation(.high).scaledToFit().padding(12)
        } else {
            Image(systemName: component.symbol).font(.system(size: 36)).foregroundStyle(Color.accentColor)
        }
    }
}

private struct ConnectorSetupCard: View {
    var information: String? = nil
    let client: InstallerClientKind
    let state: SetupItemState
    let detected: Bool
    let version: String?
    let guidance: String
    let logoAsset: String?
    let antigravityConnection: AntigravityConnector.ConnectionStatus?
    let antigravitySkills: AntigravityConnector.SkillsStatus?
    let canRemovePartial: Bool
    let disabled: Bool
    let install: () -> Void
    let update: () -> Void
    let remove: () -> Void
    let retry: () -> Void

    var body: some View {
        DesktopCatalogCard(previewHeight: 54, detailMinimumHeight: 48) {
            (logoAsset.map { Image($0) } ?? Image(systemName: "sparkle"))
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
                .foregroundStyle(Color.accentColor)
        } title: {
            HStack {
                Text(client.displayName).font(.headline)
                Spacer()
                Text(LocalizedStringKey(detected ? "Detected" : "Not detected"))
                    .font(.caption2).foregroundStyle(.secondary)
            }
        } detail: {
            VStack(alignment: .leading, spacing: 4) {
                Text(LocalizedStringKey(guidance))
                if let version { Text("Managed version \(version)").font(.caption) }
            }
        } status: {
            VStack(alignment: .leading, spacing: 5) {
                if let antigravityConnection, let antigravitySkills {
                    LabeledContent("MCP configuration", value: NSLocalizedString(antigravityConnection.label, comment: "Antigravity MCP status"))
                    LabeledContent("Global skills", value: NSLocalizedString(antigravitySkills.label, comment: "Antigravity skills status"))
                }
                if antigravityConnection == nil || state.isActive || state.failureMessage != nil || information != nil {
                    SetupStatus(state: state, information: information, installedTitle: "Configured")
                }
            }
        } actions: {
            SetupCardActions(state: state, disabled: disabled, canInstall: client != .antigravity || detected,
                             updateAvailable: antigravityConnection == .updateAvailable || antigravitySkills == .updateAvailable,
                             canRemovePartial: canRemovePartial,
                             install: install, update: update, remove: remove, retry: retry)
        } footer: {
            if !detected { DesktopTextLink("Download app", destination: client.downloadURL).font(.caption) }
        }
    }
}

private struct SetupStatus: View {
    let state: SetupItemState
    var information: String? = nil
    var installedTitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            DesktopStatus(title: title, tone: tone, symbol: symbol, spinning: state.isActive || isQueued)
            if let information, state.failureMessage == nil {
                Label(information, systemImage: "info.circle")
                    .font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
            }
            if let failure = state.failureMessage {
                Text(failure).font(.caption).foregroundStyle(.orange).textSelection(.enabled)
            }
        }
    }

    private var title: String {
        if case .active(.remove) = state { return "Uninstalling…" }
        if state == .installed, let installedTitle { return installedTitle }
        return state.statusLabel
    }
    private var isQueued: Bool { if case .queued = state { return true }; return false }
    private var symbol: String {
        switch state {
        case .notInstalled: return "circle"
        case .queued: return "clock"
        case .active: return "arrow.triangle.2.circlepath"
        case .installed, .developmentLinked: return "checkmark.circle.fill"
        case .failed: return "exclamationmark.triangle.fill"
        }
    }
    private var tone: DesktopStatus.Tone {
        switch state {
        case .installed, .developmentLinked: return .installed
        case .active(.remove), .queued, .notInstalled: return .neutral
        case .active: return .progress
        case .failed: return .attention
        }
    }
}

private struct SetupCardActions: View {
    let state: SetupItemState
    let disabled: Bool
    var canInstall = true
    var updateAvailable = false
    var canRemovePartial = false
    let install: () -> Void
    let update: () -> Void
    let remove: () -> Void
    let retry: () -> Void

    var body: some View {
        DesktopActionRow {
            switch state {
            case .notInstalled:
                DesktopActionButton(title: "Install", symbol: "arrow.down.to.line", emphasis: .primary, action: install)
                    .disabled(disabled || !canInstall)
                if canRemovePartial { DesktopActionButton(title: "Uninstall", action: remove).disabled(disabled) }
            case .installed:
                DesktopActionButton(title: "Update", symbol: "arrow.clockwise",
                    emphasis: updateAvailable ? .primary : .secondary, action: update)
                    .fontWeight(updateAvailable ? .semibold : .regular)
                    .disabled(disabled || !canInstall)
                DesktopActionButton(title: "Uninstall", action: remove).disabled(disabled)
            case .developmentLinked:
                DesktopActionButton(title: "Install bundled version", symbol: "arrow.down.to.line", emphasis: .primary, action: update)
                    .disabled(disabled || !canInstall)
                DesktopActionButton(title: "Uninstall", action: remove).disabled(disabled)
            case .failed(let operation, _):
                DesktopActionButton(title: "Retry", symbol: "arrow.clockwise", emphasis: .primary, action: retry)
                    .disabled(disabled || (operation != .remove && !canInstall))
                if canRemovePartial && operation != .remove {
                    DesktopActionButton(title: "Uninstall", action: remove).disabled(disabled)
                }
            case .queued(let operation), .active(let operation):
                DesktopActionButton(title: operation == .remove ? "Uninstalling…" : operation.progressLabel, action: {})
                    .disabled(true)
            }
        }
    }
}

private struct RemovalTarget: Identifiable {
    enum Kind { case component(String), connector(InstallerClientKind) }
    let id = UUID()
    let title: String
    let message: String
    let kind: Kind

    static func component(_ component: DesktopComponent) -> RemovalTarget {
        .init(title: String(format: NSLocalizedString("Uninstall %@?", comment: "Component removal confirmation"), component.title),
              message: "The component will be removed while other components and saved preferences are preserved.",
              kind: .component(component.id))
    }

    static func connector(_ client: InstallerClientKind) -> RemovalTarget {
        .init(title: String(format: NSLocalizedString("Uninstall %@ connection?", comment: "Connection removal confirmation"), client.displayName),
              message: "Only installer-owned Glyphs MCP settings and managed files will be removed. Modified or unowned content is preserved as a conflict.",
              kind: .connector(client))
    }
}

struct TroubleshootingLogView: View {
    @EnvironmentObject private var installer: InstallerViewModel
    @EnvironmentObject private var desktop: DesktopModel
    @State private var source: InstallerLogSource = .all
    @State private var text = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Picker("Source", selection: $source) {
                    ForEach(InstallerLogSource.allCases) { source in
                        Text(LocalizedStringKey(source.displayName)).tag(source)
                    }
                }.frame(width: 220)
                Button("Refresh", action: refresh)
                Spacer()
                Button("Copy Selected") { NSApp.sendAction(#selector(NSText.copy(_:)), to: nil, from: nil) }
                Button("Copy All") { copy(text) }
                Button("Copy Redacted Diagnostic Report") { copy(installer.redactedDiagnostics(serverEvents: desktop.recentMessages)) }
                Button("Reveal Logs in Finder", action: installer.revealLogs)
            }
            TextEditor(text: $text)
                .font(.system(.caption, design: .monospaced))
                .textSelection(.enabled)
                .frame(minWidth: 720, minHeight: 440)
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Color.primary.opacity(0.12)))
            Text("Diagnostic copies redact common authorization headers, tokens, credentials, and secrets.")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding(20)
        .onAppear(perform: refresh)
        .onChange(of: source) { _, _ in refresh() }
    }

    private func refresh() {
        text = installer.logText(source: source, serverEvents: desktop.recentMessages)
    }

    private func copy(_ value: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(value, forType: .string)
    }
}

/// Keep the native scrollbar and let content reach the adjacent dividers.
struct ScrollEdgeShadowView<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var contrast
    @State private var coordinateSpace = UUID()
    @State private var contentFrame: CGRect = .zero
    @ViewBuilder var content: () -> Content
    private let shadowDepth: CGFloat = 12

    var body: some View {
        GeometryReader { viewport in
            ScrollView {
                content().onGeometryChange(for: CGRect.self) { geometry in
                    geometry.frame(in: .named(coordinateSpace))
                } action: { contentFrame = $0 }
            }
            .coordinateSpace(name: coordinateSpace)
            .overlay(alignment: .top) { edgeShadow(hiddenDistance: -contentFrame.minY, top: true) }
            .overlay(alignment: .bottom) { edgeShadow(hiddenDistance: contentFrame.maxY - viewport.size.height, top: false) }
        }
    }

    private func edgeShadow(hiddenDistance: CGFloat, top: Bool) -> some View {
        let opacity = colorScheme == .dark ? 0.24 : 0.07
        let strength = min(max(hiddenDistance, 0) / shadowDepth, 1)
        return LinearGradient(
            stops: [.init(color: .black.opacity(contrast == .increased ? opacity * 1.6 : opacity), location: 0),
                    .init(color: .black.opacity(opacity * 0.3), location: 0.4),
                    .init(color: .clear, location: 1)],
            startPoint: top ? .top : .bottom,
            endPoint: top ? .bottom : .top
        )
        .frame(height: shadowDepth).opacity(strength).allowsHitTesting(false).accessibilityHidden(true)
    }
}

// Glyphs owns the install prompt and the resulting bundle. Keep this external
// companion out of Install All, server receipts and automatic removal.
private struct IncrementalWebfontsCard: View {
    @EnvironmentObject private var installer: InstallerViewModel
    @State private var downloading = false
    @State private var requested = false
    @State private var existing: URL?
    @State private var failure: String?

    var body: some View {
        DesktopCatalogCard {
            Image(systemName: "textformat.abc").font(.system(size: 36))
                .foregroundStyle(Color.accentColor).accessibilityHidden(true)
        } title: {
            Text("Incremental Webfonts").font(.headline)
        } detail: {
            Text("Export an incremental WOFF2, font patches and a complete fallback from Glyphs 4.")
        } status: {
            DesktopStatus(title: status, tone: downloading ? .progress : .neutral, spinning: downloading)
        } actions: {
            if let existing {
                DesktopActionButton(title: "Show in Finder") {
                    NSWorkspace.shared.activateFileViewerSelecting([existing])
                }
            } else {
                DesktopActionButton(title: "Install with Glyphs…", emphasis: .primary, action: install)
                    .disabled(downloading || installer.operationsBusy || installer.application == nil)
            }
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                if let failure { Text(failure).foregroundStyle(.orange).textSelection(.enabled) }
                Text("Native for Apple silicon and Intel. Includes the W3C encoder. Some language data downloads on request.")
                DesktopTextLink("Setup and source on GitHub", destination: GlyphsIFTArchive.project)
            }.font(.caption).foregroundStyle(.secondary)
        }
        .onAppear { existing = GlyphsIFTArchive.installedCopy() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            existing = GlyphsIFTArchive.installedCopy()
            requested = false
        }
    }

    private var status: String {
        if downloading { return "Verifying download…" }
        if existing != nil { return "Existing copy found" }
        if requested { return "Confirm in Glyphs, then reopen Glyphs" }
        if installer.application == nil { return "Glyphs 4 required" }
        return "Native preview · 1.0 beta 1"
    }

    private func install() {
        guard !downloading, !installer.operationsBusy, let app = installer.application?.appURL else { return }
        existing = GlyphsIFTArchive.installedCopy()
        guard existing == nil else { return }
        downloading = true
        failure = nil
        Task { @MainActor in
            defer { downloading = false }
            do {
                let plugin = try await GlyphsIFTArchive.download()
                existing = GlyphsIFTArchive.installedCopy()
                guard existing == nil, !installer.operationsBusy, installer.application?.appURL == app else {
                    failure = AppLocalization.text("Setup changed during the download. Check the selected Glyphs app and existing plug-ins.")
                    return
                }
                _ = try await NSWorkspace.shared.open([plugin], withApplicationAt: app, configuration: .init())
                requested = true
            } catch {
                failure = error.presentationDescription()
            }
        }
    }
}

private enum GlyphsIFTArchive {
    static let project = URL(string: "https://github.com/thierryc/GlyphsIFT")!
    static let version = "1.0.0-beta.1"
    static let checksum = "3ecaabdd8e59a3c52e772468baf2f1f3c8e009d1b2b98cf660b0c51f29ed5e5e"
    static let name = "Incremental Webfonts.glyphsFileFormat"
    static let identifier = "com.thierrycharbonnel.IncrementalWebfontsExporter"

    static func installedCopy(home: URL = FileManager.default.homeDirectoryForCurrentUser) -> URL? {
        let folder = home.appendingPathComponent("Library/Application Support/Glyphs 4/Plugins")
        let items = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        return items?.first { url in
            url.lastPathComponent == name || (url.pathExtension == "glyphsFileFormat" &&
                Bundle(url: url.resolvingSymlinksInPath())?.bundleIdentifier == identifier)
        }
    }

    static func download() async throws -> URL {
        let url = project.appendingPathComponent("releases/download/v\(version)/GlyphsIFT-\(version).zip")
        let (file, response) = try await URLSession.shared.download(from: url)
        defer { try? FileManager.default.removeItem(at: file) }
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return try extract(file)
    }

    static func extract(_ file: URL) throws -> URL {
        guard let bytes = try file.resourceValues(forKeys: [.fileSizeKey]).fileSize, bytes == 24_217_078,
              SHA256.hash(data: try Data(contentsOf: file)).map({ String(format: "%02x", $0) }).joined() == checksum
        else { throw InstallerError.localized("The GlyphsIFT download failed verification. No plug-in was opened.") }

        // Glyphs may read the bundle after the Open event returns. Leave the
        // unique staging directory in macOS temporary storage on success.
        let fm = FileManager.default
        let stage = fm.temporaryDirectory.appendingPathComponent("GlyphsIFT-" + UUID().uuidString)
        try fm.createDirectory(at: stage, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        do {
            let ditto = Process()
            ditto.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
            ditto.arguments = ["-x", "-k", file.path, stage.path]
            try ditto.run()
            ditto.waitUntilExit()
            let plugin = stage.appendingPathComponent(name)
            guard ditto.terminationStatus == 0, let bundle = Bundle(url: plugin), bundle.bundleIdentifier == identifier,
                  bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String == "10002",
                  fm.isExecutableFile(atPath: plugin.appendingPathComponent("Contents/MacOS/GlyphsIFT").path),
                  fm.isExecutableFile(atPath: plugin.appendingPathComponent("Contents/Helpers/font2ift").path),
                  fm.fileExists(atPath: plugin.appendingPathComponent("Contents/Resources/encoder-manifest.json").path),
                  fm.fileExists(atPath: plugin.appendingPathComponent("Contents/CodeResources").path)
            else { throw InstallerError.localized("The Incremental Webfonts bundle could not be verified.") }
            return plugin
        } catch {
            try? fm.removeItem(at: stage)
            throw error
        }
    }
}
