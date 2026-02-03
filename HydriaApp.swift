import SwiftUI

@main
struct HydriaApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            OnboardingCoordinatorView()
        }
    }
}