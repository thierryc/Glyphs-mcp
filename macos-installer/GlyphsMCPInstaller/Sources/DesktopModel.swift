import AppKit
import Foundation
import SwiftUI
import GlyphsMCPInstallerCore

@MainActor
final class DesktopModel: ObservableObject {
    @Published private(set) var installation = DesktopInstallation()
    @Published private(set) var status: DesktopServerStatus?
    @Published private(set) var lastObserved: Date?
    @Published private(set) var notice = ""
    @Published private(set) var stale = false
    @Published private(set) var controlAction: String?
    var controlling: Bool { controlAction != nil }
    var controlProgress: String? { DesktopDiagnostics.controlProgress(controlAction) }
    private var lastGlyphsHealth: DesktopGlyphsHealth?
    var healthReport: DesktopGlyphsHealthReport {
        DesktopGlyphsHealthReport(health: glyphsRunning ? status?.health : lastGlyphsHealth,
                                 glyphsRunning: glyphsRunning, stale: stale, checking: status?.bridge.checking == true)
    }
    var statusSymbol: String { DesktopDiagnostics.statusSymbol(running: serviceRunning, stale: stale, status: status) }
    var statusColor: Color {
        switch DesktopDiagnostics.statusTone(running: serviceRunning, stale: stale, status: status) {
        case .ready: return .green
        case .active: return .accentColor
        case .unavailable: return .secondary
        }
    }
    var activityNotice: String? {
        guard stale else { return nil }
        return serviceRunning == false ? "Last result from before the server stopped." : "Activity unavailable · showing the last observation"
    }
    @Published private(set) var serviceRunning: Bool?
    @Published private(set) var recentMessages: [String] = []
    @Published private(set) var setupRequested = false
    func requestSetup() { setupRequested = true }
    func consumeSetupRequest() { setupRequested = false }
    var onWelcome: (() -> Void)?
    func showWelcome() { onWelcome?() }
    @Published private(set) var tasks: [DesktopTask] = []
    @Published private(set) var proofUsage: [DesktopProofUsage]?
    private var taskIndex: [DesktopTaskReference] = []
    @Published private(set) var tasksNotice: String?
    @Published private(set) var taskHistoryNotice: String?
    @Published private(set) var tasksHistoryPageNotice: String?
    @Published private(set) var supportsAutomaticTaskHistory = false
    private var taskRevision: String?
    private var taskClosedCount = 0
    private var loadedEarlierPages = false
    private var completeTaskIndex = false
    private var selectedTaskID: String?
    private var taskGeneration = UUID()
    private var taskRequests = DesktopTaskRequests()
    private var pendingTaskClear = false
    private var historySync: Task<Void, Never>?
    @Published private(set) var tasksStale = false
    @Published private(set) var tasksLoading = false
    @Published private(set) var tasksObservedAt: Date?
    @Published private(set) var tasksNextCursor: Int?
    @Published private(set) var tasksRequested = false
    @Published private(set) var glyphsRunning = DesktopModel.isGlyphsRunning()
    private static func isGlyphsRunning() -> Bool {
        NSWorkspace.shared.runningApplications.contains { app in
            guard GlyphsRunningProcessDetector.supportedBundleIdentifiers.contains(app.bundleIdentifier ?? ""),
                  let url = app.bundleURL else { return false }
            return !GlyphsCopySelectionPolicy.copies(from: GlyphsApplicationDetector.allApplications(candidates: [url])).isEmpty
        }
    }
    private lazy var taskReadState = DesktopTaskReadState(defaults: .standard, namespace: installation.root.path)
    private lazy var taskHistoryState = DesktopTaskHistoryState(defaults: .standard, namespace: installation.root.path)
    var visibleTasks: [DesktopTask] { tasks.filter { taskHistoryState.isVisible($0) } }
    var activeTasks: [DesktopTask] { tasks.filter { $0.taskGroup == "active" && taskHistoryState.isVisible($0) } }
    var canClearTaskHistory: Bool {
        taskIndex.contains { $0.closed && taskHistoryState.isVisible($0) } ||
            (!completeTaskIndex && taskClosedCount > taskHistoryState.clearedIDs.count)
    }
    var hasClearedTaskHistory: Bool { !taskHistoryState.clearedIDs.isEmpty }
    func setSelectedTaskID(_ id: String?) { selectedTaskID = id }
    func selectedTask(id: String?) -> DesktopTask? { visibleTasks.first { $0.id == id } }
    func taskIsAddressable(id: String) -> Bool {
        taskIndex.contains { $0.id == id && taskHistoryState.isVisible($0) }
    }
    func clearClosedTaskHistory() {
        if completeTaskIndex {
            applyTaskClear(taskIndex)
        } else {
            pendingTaskClear = true
            Task { await refreshTasks() }
        }
    }
    private func applyTaskClear(_ index: [DesktopTaskReference]) {
        objectWillChange.send()
        taskHistoryState.clearClosed(index)
        tasksNextCursor = nil
        startHistorySync()
    }
    func restoreTaskHistory() {
        objectWillChange.send()
        taskHistoryState.restore()
        taskRevision = nil // Re-evaluate pagination, including locally hidden rows.
        startHistorySync()
        Task { await refreshTasks() }
    }
    func isUnread(_ task: DesktopTask) -> Bool { taskReadState.isUnread(task) }
    func readTask(_ task: DesktopTask) {
        guard taskReadState.isUnread(task) else { return }
        objectWillChange.send(); taskReadState.read(task)
    }
    func requestTasks() { tasksRequested = true }
    func consumeTasksRequest() { tasksRequested = false }

    private var visibility = DesktopMonitorPolicy()
    private var sampler: Task<Void, Never>?
    private var refreshing = false
    private let monitor = DesktopInstallationMonitor()
    private typealias TokenRead = Task<String, Error>
    private var jobEvents: DesktopJobEvents?
    private var eventPending = false
    private var lastAttempt = ContinuousClock.now
    private let runner = ProcessRunner()
    private var observers: [NSObjectProtocol] = []

    var title: String {
        DesktopDiagnostics.serverTitle(
            hasServer: installation.hasServer,
            running: serviceRunning,
            status: status,
            hasNotice: !notice.isEmpty,
            stale: stale
        )
    }
    var needsGlyphsRecovery: Bool {
        DesktopDiagnostics.needsGlyphsRecovery(hasServer: installation.hasServer,
            running: serviceRunning, stale: stale, status: status, hasNotice: !notice.isEmpty)
    }
    var canControl: Bool { !controlling && !stale && status?.controlProtocol == 1 && status?.isBusy == false }
    var canChangeSettings: Bool { installation.hasServer && !controlling && (serviceRunning == false || canControl) }
    var tokenURL: URL { installation.tokenURL }

    init() {
        let center = NSWorkspace.shared.notificationCenter
        for event in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification, NSWorkspace.didActivateApplicationNotification] {
            observers.append(center.addObserver(forName: event, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor in
                    guard let self, self.visibility.visible || self.visibility.menuBarVisible || self.visibility.dashboardVisible else { return }
                    await self.refresh()
                }
            })
        }
    }
    deinit {
        sampler?.cancel()
        historySync?.cancel()
        for observer in observers { NSWorkspace.shared.notificationCenter.removeObserver(observer) }
    }

    func setVisible(_ surface: String, _ visible: Bool) {
        if visible { visibility.surfaces.insert(surface) } else { visibility.surfaces.remove(surface) }
        updateSampler()
        if visible { Task { await refresh() } }
    }
    func setDashboardVisible(_ visible: Bool) {
        visibility.dashboardVisible = visible
        updateEventMonitor()
        updateSampler()
        if visible { Task { await refresh() } }
    }
    var showsActivityDot: Bool { status?.showsActivityDot(stale: stale, running: serviceRunning) == true }

    func setMenuBarVisible(_ visible: Bool) {
        guard visible != visibility.menuBarVisible else { return }
        visibility.menuBarVisible = visible
        updateEventMonitor()
        updateSampler()
        if visible { Task { await refresh() } }
    }

    private func updateEventMonitor() {
        if visibility.menuBarVisible || visibility.dashboardVisible {
            if jobEvents == nil {
                jobEvents = DesktopJobEvents(root: installation.root) { [weak self] in self?.jobStateChanged() }
            }
        } else { jobEvents?.stop(); jobEvents = nil; eventPending = false }
    }

    private func jobStateChanged() {
        // Status reconciliation can itself persist native progress. While busy,
        // the existing two-second sampler covers those events without feedback.
        if showsActivityDot && sampler != nil && !refreshing { return }
        eventPending = true
        updateSampler()
    }

    private func updateSampler() {
        sampler?.cancel(); sampler = nil
        let regular = visibility.interval(busy: showsActivityDot)
        guard regular != nil || eventPending else { return }
        // Coalesce notifications and keep requests at least two seconds apart.
        // Idle, hidden surfaces use no recurring timer at all.
        let since = lastAttempt.duration(to: .now)
        let delay: Duration = eventPending ? max(.milliseconds(200), .seconds(2) - since) : .seconds(regular!)
        sampler = Task { [weak self] in
            do { try await Task.sleep(for: delay) } catch { return }
            guard let self, !Task.isCancelled else { return }
            self.sampler = nil
            await self.refresh()
        }
    }

    func refresh() async {
        let before = taskGeneration
        let current = await monitor.installation()
        guard before == taskGeneration, !Task.isCancelled else { return }
        updateInstallation(current)
        let generation = taskGeneration
        let token = current.hasServer && !controlling ? readToken() : nil
        if let token {
            Task {
                guard generation == taskGeneration else { return }
                await refreshTasks(initialToken: token)
            }
            startHistorySync()
        }
        eventPending = false
        lastAttempt = .now
        updateSampler()
        await refreshStatus(current, tokenRead: token)
    }

    private func readToken() -> TokenRead {
        let url = tokenURL
        return Task { [monitor] in try await monitor.token(at: url) }
    }

    private func updateInstallation(_ current: DesktopInstallation) {
        guard current != installation else { return }
        let changedRoot = current.root != installation.root
        let changedServer = changedRoot || current.port != installation.port ||
            current.hasServer != installation.hasServer || current.tokenURL != installation.tokenURL ||
            current.expectedSidecarIdentity != installation.expectedSidecarIdentity
        installation = current
        guard changedServer else { return }
        lastGlyphsHealth = nil
        proofUsage = nil
        taskGeneration = UUID()
        historySync?.cancel(); historySync = nil
        pendingTaskClear = false; taskRequests = DesktopTaskRequests()
        supportsAutomaticTaskHistory = false
        loadedEarlierPages = false; completeTaskIndex = false; taskRevision = nil
        tasksNextCursor = nil; taskHistoryNotice = nil; tasksHistoryPageNotice = nil
        if changedRoot {
            taskReadState = DesktopTaskReadState(defaults: .standard, namespace: current.root.path)
            taskHistoryState = DesktopTaskHistoryState(defaults: .standard, namespace: current.root.path)
            tasks = []; taskIndex = []; taskClosedCount = 0; selectedTaskID = nil
            tasksObservedAt = nil; tasksNotice = nil; tasksStale = false
            jobEvents?.stop(); jobEvents = nil; updateEventMonitor()
        }
    }

    private func refreshStatus(_ current: DesktopInstallation, tokenRead: TokenRead?) async {
        guard !refreshing else { return }
        // A control request can outlast the pending timer. Keep the monitor
        // scheduled while the shared control helper owns the service.
        guard !controlling else { updateSampler(); return }
        let wasBusy = showsActivityDot
        refreshing = true
        defer {
            refreshing = false
            if showsActivityDot != wasBusy { updateSampler() }
        }
        let running = Self.isGlyphsRunning()
        if running && !glyphsRunning { lastGlyphsHealth = nil }
        glyphsRunning = running
        let generation = taskGeneration
        guard current.hasServer, let tokenRead else {
            status = nil; notice = ""; stale = false; serviceRunning = nil
            tasksStale = tasksObservedAt != nil
            tasksNotice = NSLocalizedString("Install Glyphs MCP in Setup to show Tasks.", comment: "Tasks prerequisite")
            return
        }
        do {
            let token = try await tokenRead.value
            guard generation == taskGeneration, !controlling, !Task.isCancelled else { return }
            let request = DesktopStatusRequest.make(port: current.port, token: token)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard generation == taskGeneration, !controlling, !Task.isCancelled else { return }
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                let code = (response as? HTTPURLResponse)?.statusCode
                remember("Activity request: HTTP \(code.map(String.init) ?? "unknown").")
                throw InstallerError.userFacing(DesktopDiagnostics.statusFailure(code))
            }
            let observed = try await Task.detached(priority: .utility) { try DesktopStatusRequest.decode(data) }.value
            guard generation == taskGeneration, !controlling, !Task.isCancelled else { return }
            // A reachable sidecar can lose its bridge data as soon as Glyphs quits.
            if let health = observed.health, health.version == 1, health.available == true {
                let footprint = health.signals?["footprint"]
                if lastGlyphsHealth == nil || (footprint?.available == true && footprint?.bytes != nil) {
                    lastGlyphsHealth = health
                }
            }
            if observed != status {
                let old = Dictionary(uniqueKeysWithValues: (status?.activity?.jobs ?? []).map { ($0.jobId, $0.phase) })
                for job in observed.activity?.jobs ?? [] where old[job.jobId] != job.phase {
                    remember("\(job.jobId): \(job.title)\(job.message.map { " — " + $0 } ?? "")")
                }
                status = observed
            }
            lastObserved = Date(); stale = observed.statusObservation?.stale ?? false; serviceRunning = true
            // Development links are mutable by design and use a lightweight
            // receipt without immutable payload fingerprints. Their explicit
            // Setup status is the trust signal; managed installs still require
            // the normal sidecar and bridge identity checks.
            notice = installation.isDevelopmentLinked ? "" : observed.identityIssues(
                expectedSidecar: installation.expectedSidecarHash,
                expectedBridge: installation.expectedBridgeHash
            ).map { AppLocalization.text($0) }.joined(separator: "\n")
        } catch is CancellationError {
        } catch {
            guard generation == taskGeneration, !Task.isCancelled, !controlling else { return }
            stale = true
            let observed = try? await serviceAction("status")
            guard generation == taskGeneration, !Task.isCancelled, !controlling else { return }
            let data = observed?["data"] as? [String: Any]
            let processRunning = data?["processRunning"] as? Bool
            serviceRunning = processRunning ?? (data?["running"] as? Bool)
            let message = DesktopDiagnostics.statusFailure(error, running: serviceRunning)
            if serviceRunning == false { notice = "" }
            else if notice != message { notice = message; remember(message) }
        }
    }

    func refreshTasks(loadMore: Bool = false) async {
        await refreshTasks(loadMore: loadMore, initialToken: nil)
    }

    private func refreshTasks(loadMore: Bool = false, initialToken: TokenRead?) async {
        var token = initialToken
        guard installation.hasServer, !controlling else { return }
        if loadMore && tasksNextCursor == nil { return }
        taskRequests.enqueue(loadMore: loadMore)
        guard !tasksLoading else { return }
        tasksLoading = true
        defer { tasksLoading = false }
        while !controlling && installation.hasServer, let request = taskRequests.takeNext() {
            let pageRequest = request == .earlier
            if pageRequest && tasksNextCursor == nil { continue }
            let clear = pendingTaskClear
            pendingTaskClear = false
            await fetchTasks(loadMore: pageRequest, clear: clear, tokenRead: token ?? readToken())
            token = nil
        }
    }

    private nonisolated func requestTaskPage(port: Int, token: String, cursor: Int, revision: String?,
                                             includeIndex: Bool) async throws -> DesktopTaskPage {
        let request = DesktopTaskPage.request(port: port, token: token, cursor: cursor,
                                              revision: revision, includeIndex: includeIndex)
        let (data, response) = try await URLSession.shared.data(for: request)
        let code = (response as? HTTPURLResponse)?.statusCode
        if code == 404 { throw TaskInventoryError.unsupported }
        guard code == 200 else { throw URLError(.badServerResponse) }
        struct Envelope: Decodable { let ok: Bool; let data: DesktopTaskPage? }
        let envelope = try JSONDecoder().decode(Envelope.self, from: data)
        guard envelope.ok, let page = envelope.data,
              page.version == 1 || (page.version == 2 && page.revision != nil && page.closedCount != nil) else {
            throw URLError(.cannotParseResponse)
        }
        return page
    }

    private enum TaskInventoryError: Error { case unsupported }
    private func fetchTasks(loadMore: Bool, clear: Bool, tokenRead: TokenRead) async {
        let generation = taskGeneration
        let requestedRevision = taskRevision
        func current() -> Bool { generation == taskGeneration && requestedRevision == taskRevision && !controlling && !Task.isCancelled }
        do {
            let token = try await tokenRead.value
            guard current() else { return }
            let port = installation.port
            let cursor = loadMore ? tasksNextCursor ?? 0 : 0
            var page = try await requestTaskPage(port: port, token: token, cursor: cursor,
                                                 revision: clear ? nil : taskRevision, includeIndex: clear)
            guard current() else { return }
            if page.version == 2 && page.unchanged == true {
                guard !clear, !loadMore, page.revision == taskRevision else { throw URLError(.cannotParseResponse) }
                if proofUsage != page.proofUsage { proofUsage = page.proofUsage }
                tasksObservedAt = Date(timeIntervalSince1970: page.observedAt)
                tasksStale = false; tasksNotice = nil
                return
            }
            let replaced = page.version == 2 && (page.reset == true || page.revision != taskRevision)
            let pageIDs = Set(page.tasks.map(\.id))
            let selectedMissing = selectedTaskID.map { !pageIDs.contains($0) } ?? false
            if replaced && page.index == nil && (loadedEarlierPages || selectedMissing || hasClearedTaskHistory) {
                // Only request the full ID/revision index when reconciling older or hidden rows.
                page = try await requestTaskPage(port: port, token: token, cursor: 0, revision: nil, includeIndex: true)
                guard current() else { return }
            }
            var rows = page.mergingHistory(replaced && page.index == nil ? [] : tasks)
            if let index = page.index {
                var previouslyLoaded = Set(tasks.map(\.id))
                if let selectedTaskID { previouslyLoaded.insert(selectedTaskID) }
                var loadedIDs = Set(rows.map(\.id))
                // An earlier row's revision can change even if its ID and order stay the same.
                // Re-read each affected page once before publishing the new generation.
                for (offset, reference) in index.filter(\.closed).enumerated()
                    where previouslyLoaded.contains(reference.id) && !loadedIDs.contains(reference.id) {
                    let replacement = try await requestTaskPage(port: port, token: token, cursor: offset,
                                                                revision: offset == 0 ? nil : page.revision, includeIndex: false)
                    guard current() else { return }
                    guard replacement.reset != true, replacement.revision == page.revision,
                          replacement.index == nil || replacement.index == page.index,
                          replacement.tasks.contains(where: { $0.id == reference.id }) else {
                        throw URLError(.resourceUnavailable)
                    }
                    rows = replacement.mergingHistory(rows)
                    loadedIDs.formUnion(replacement.tasks.map(\.id))
                }
            }
            if clear && page.index == nil && page.nextCursor != nil { throw URLError(.cannotParseResponse) }
            let retainedIndex = page.version == 2 && page.revision == taskRevision && completeTaskIndex ? taskIndex : nil
            let fullIndex = page.index ?? retainedIndex
            let index = fullIndex ?? rows.map(DesktopTaskReference.init)
            completeTaskIndex = fullIndex != nil || (page.nextCursor == nil && cursor == 0) ||
                (page.closedCount != nil && rows.filter(\.closed).count == page.closedCount)
            taskClosedCount = page.closedCount ?? index.filter(\.closed).count
            taskIndex = index
            if loadMore && cursor > 0 && page.reset != true { loadedEarlierPages = true }
            taskReadState.observeIndex(index, observedAt: Date(timeIntervalSince1970: page.observedAt))
            taskHistoryState.observeIndex(index, pruneMissing: completeTaskIndex)
            taskRevision = page.revision
            supportsAutomaticTaskHistory = page.version == 2
            tasks = rows
            if cursor == 0 && proofUsage != page.proofUsage { proofUsage = page.proofUsage }
            tasksNextCursor = page.nextHistoryCursor(in: rows, ignoring: taskHistoryState.clearedIDs, fullIndex: fullIndex)
            if completeTaskIndex && !canClearTaskHistory { tasksNextCursor = nil }
            if clear { applyTaskClear(index) }
            tasksObservedAt = Date(timeIntervalSince1970: page.observedAt)
            tasksStale = false; tasksNotice = nil
            if loadMore || replaced || tasksNextCursor == nil { tasksHistoryPageNotice = nil }
        } catch {
            guard current() else { return }
            if loadMore {
                tasksHistoryPageNotice = NSLocalizedString("Could not load earlier tasks.", comment: "Task history page failure")
            } else {
                tasksStale = tasksObservedAt != nil
                tasksNotice = error is TaskInventoryError
                    ? NSLocalizedString("Update Glyphs MCP to show Tasks.", comment: "Older task inventory")
                    : DesktopDiagnostics.taskRefreshFailure(error, processRunning: serviceRunning)
            }
        }
    }

    private func startHistorySync() {
        guard historySync == nil, !taskHistoryState.pendingOperations.isEmpty, installation.hasServer, !controlling else { return }
        let generation = taskGeneration
        historySync = Task {
            await syncTaskHistory(generation: generation)
            if generation == taskGeneration { historySync = nil }
        }
    }

    private func syncTaskHistory(generation: UUID) async {
        guard !taskHistoryState.pendingOperations.isEmpty else { taskHistoryNotice = nil; return }
        do {
            let token = try String(contentsOf: tokenURL, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
            // Bound work per refresh; the persisted queue survives app shutdown.
            for _ in 0..<10 {
                guard let operation = taskHistoryState.pendingOperations.first else { break }
                var request = URLRequest(url: URL(string: "http://127.0.0.1:\(installation.port)/internal/task-history")!)
                request.httpMethod = "POST"; request.timeoutInterval = 5
                request.cachePolicy = .reloadIgnoringLocalCacheData
                request.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                struct Payload: Encodable { let action: String; let records: [DesktopTaskHistoryState.Record] }
                request.httpBody = try JSONEncoder().encode(Payload(action: operation.action, records: operation.records))
                let (data, response) = try await URLSession.shared.data(for: request)
                guard generation == taskGeneration, !controlling, !Task.isCancelled else { return }
                if (response as? HTTPURLResponse)?.statusCode == 404 {
                    taskHistoryNotice = NSLocalizedString("Update the sidecar to enable 30-day cleanup. History remains hidden.", comment: "History compatibility")
                    return
                }
                struct Envelope: Decodable { struct Result: Decodable { let version: Int }; let ok: Bool; let data: Result? }
                let envelope = try JSONDecoder().decode(Envelope.self, from: data)
                guard (response as? HTTPURLResponse)?.statusCode == 200, envelope.ok, envelope.data?.version == 1 else {
                    throw URLError(.badServerResponse)
                }
                let oldHiddenIDs = taskHistoryState.clearedIDs
                taskHistoryState.acknowledge(operation)
                if oldHiddenIDs != taskHistoryState.clearedIDs {
                    taskRevision = nil
                    Task { await refreshTasks() }
                }
            }
            taskHistoryNotice = taskHistoryState.pendingOperations.isEmpty ? nil : NSLocalizedString("History changes are waiting to sync.", comment: "History outbox")
        } catch {
            guard generation == taskGeneration else { return }
            taskHistoryNotice = NSLocalizedString("History changes are waiting to sync. The 30-day period starts when the server receives Clear.", comment: "History offline")
        }
    }

    func taskRecovery(_ task: DesktopTask, choice: DesktopTaskRecovery.Action? = nil,
                      revision: Int? = nil) async throws -> DesktopTaskRecovery {
        guard let identity = task.workflowId ?? task.jobId else {
            throw InstallerError.localized("This task could not be identified. Refresh Tasks before choosing.")
        }
        guard installation.hasServer, !controlling else {
            throw InstallerError.localized("Connect to the server before using Recovery Options.")
        }
        let generation = taskGeneration
        let identityKey = task.workflowId == nil ? "job_id" : "workflow_id"
        var payload: [String: Any] = ["action": "options", identityKey: identity]
        if let choice, let revision {
            payload = ["action": "respond", identityKey: identity,
                       "expected_revision": revision, "action_token": choice.token]
        }
        let token = try String(contentsOf: tokenURL, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
        var request = URLRequest(url: URL(string: "http://127.0.0.1:\(installation.port)/internal/task-recovery")!)
        request.httpMethod = "POST"; request.timeoutInterval = 30
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard generation == taskGeneration, !Task.isCancelled else { throw CancellationError() }
        if (response as? HTTPURLResponse)?.statusCode == 404 {
            throw InstallerError.localized("Update the sidecar to use Recovery Options. You can still review this task in your agent.")
        }
        struct Failure: Decodable { let message: String }
        struct Envelope: Decodable { let ok: Bool; let data: DesktopTaskRecovery?; let error: Failure? }
        let result = try JSONDecoder().decode(Envelope.self, from: data)
        guard (response as? HTTPURLResponse)?.statusCode == 200, result.ok,
              let recovery = result.data,
              (task.workflowId != nil ? recovery.workflowId == identity : recovery.workflowId == nil && recovery.jobId == identity) else {
            throw InstallerError.userFacing(result.error?.message ?? "The task outcome could not be confirmed. Check again before choosing.")
        }
        if choice != nil { await refreshTasks() }
        return recovery
    }

    private func serviceAction(_ action: String, value: String? = nil) async throws -> [String: Any] {
        guard let python = installation.python else { throw InstallerError.localized("The MCP server is not installed.") }
        var args = ["-I", "-B", installation.root.appendingPathComponent("sidecar/control.py").path, action]
        if let value { args.append(value) }
        let result = try await runner.runCapturing(executable: python, args: args, timeout: 35)
        let object = try JSONSerialization.jsonObject(with: Data(result.stdout.utf8)) as? [String: Any]
        guard result.exitCode == 0, object?["ok"] as? Bool == true, let object else {
            throw InstallerError.userFacing(object?["error"] as? String ?? "The MCP server action could not complete.")
        }
        return object
    }

    private static let postUpdateServicePausedKey = "postUpdate.restorePausedService"

    func stopForInstallation(restoreAfterUpdate: Bool = false) async throws {
        guard !controlling else { throw InstallerError.localized("A service control is already in progress.") }
        await refresh()
        guard installation.hasServer, serviceRunning != false else { return }
        guard canControl else { throw InstallerError.userFacing(!stale && status?.isBusy == true ? "Wait for the current font task to finish before closing Glyphs." : "The MCP server could not be stopped safely. Open Glyphs and finish any pending dialogs, then Refresh Setup. If it still fails, check the troubleshooting logs before changing components.") }
        controlAction = "stop"
        defer { controlAction = nil }
        if restoreAfterUpdate {
            UserDefaults.standard.set(true, forKey: Self.postUpdateServicePausedKey)
        }
        _ = try await serviceAction("stop")
        serviceRunning = false; stale = status != nil
    }

    func restoreServiceAfterPostUpdate() async throws {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: Self.postUpdateServicePausedKey) else { return }
        guard !controlling else { throw InstallerError.localized("A service control is already in progress.") }
        controlAction = "start"
        defer { controlAction = nil }
        let state = try await serviceAction("start")
        serviceRunning = state["processRunning"] as? Bool ?? state["running"] as? Bool
        defaults.removeObject(forKey: Self.postUpdateServicePausedKey)
    }

    func control(_ action: String, value: String? = nil) {
        guard !controlling, installation.python != nil else { return }
        controlAction = action; notice = ""
        Task {
            do {
                let result = try await serviceAction(action, value: value)
                let data = result["data"] as? [String: Any]
                serviceRunning = data?["processRunning"] as? Bool ?? data?["running"] as? Bool
                if action == "stop" { stale = status != nil }
                updateInstallation(DesktopInstallation())
            } catch { notice = error.presentationDescription(); remember(notice); controlAction = nil; return }
            controlAction = nil
            if action != "stop" { await refresh() }
        }
    }

    private func remember(_ message: String) {
        let bounded = String(message.prefix(500))
        if recentMessages.last?.hasSuffix(bounded) == true { return }
        recentMessages.append(Date().formatted(date: .omitted, time: .standard) + " " + bounded)
        recentMessages = Array(recentMessages.suffix(20))
    }

    func copyDiagnostics() {
        let token = (try? String(contentsOf: tokenURL, encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let details = "Glyphs MCP \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") ?? "unknown")\nInstalled components: \(installation.version ?? "unknown") (bridge \(status?.bridge.bridgeVersion ?? "unavailable"))\n\(title)\n\(notice)\nComponents: \(installation.components.sorted().joined(separator: ", "))\nSidecar identity: \(status?.runtimeId ?? "unavailable") \(status?.codeHash ?? "unavailable")\nBridge identity: \(status?.bridge.runtimeId ?? "unavailable") \(status?.bridge.codeHash ?? "unavailable")\nMCP endpoint: \(installation.endpoint)\nPython: \(installation.python?.path ?? "unavailable")\nWorker: \(status?.worker.executable ?? "unavailable")\nLast observation: \(lastObserved?.description ?? "none")\n\(recentMessages.joined(separator: "\n"))"
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(DesktopDiagnostics.redact(details, secrets: [token]), forType: .string)
    }
}
