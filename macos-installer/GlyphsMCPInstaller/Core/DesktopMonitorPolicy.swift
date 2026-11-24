import Foundation

public struct DesktopMonitorPolicy {
    public var dashboardVisible = false
    public var surfaces: Set<String> = []
    public var menuBarVisible = false
    public init() {}
    public var visible: Bool { surfaces.contains("statusMenu") || (dashboardVisible && (surfaces.contains("setup") || surfaces.contains("tasks"))) }
    public func interval(busy: Bool) -> UInt64? {
        visible ? (busy ? 2 : 5) : menuBarVisible && busy ? 2 : nil
    }
}

public enum DesktopLaunchPolicy {
    public static let welcomeCompletedKey = "desktopWelcomeCompleted.v1"
    private static let menuBarGreetingShownKey = "desktopMenuBarGreetingShown.v1"

    public static func shouldOfferMenuBarGreeting(loginLaunch: Bool, defaults: UserDefaults) -> Bool {
        !loginLaunch && showsMenuBar(defaults: defaults) && !defaults.bool(forKey: menuBarGreetingShownKey)
    }
    public static func recordMenuBarGreetingShown(defaults: UserDefaults) {
        defaults.set(true, forKey: menuBarGreetingShownKey)
    }

    public static func showsWelcome(loginLaunch: Bool, defaults: UserDefaults) -> Bool {
        !loginLaunch && !defaults.bool(forKey: welcomeCompletedKey)
    }
    public static func completeWelcome(defaults: UserDefaults) {
        defaults.set(true, forKey: welcomeCompletedKey)
    }
    public static func showsDashboard(loginLaunch: Bool) -> Bool { !loginLaunch }
    public static func showsMenuBar(defaults: UserDefaults) -> Bool {
        defaults.object(forKey: DesktopIdentity.showMenuBarKey) as? Bool ?? true
    }
}
