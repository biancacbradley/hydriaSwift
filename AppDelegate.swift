import UIKit
import UserNotifications

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        // Set notification center delegate
        UNUserNotificationCenter.current().delegate = self
        
        return true
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    
    /// Handle notification when app is in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }
    
    /// Handle notification response (user tapped notification or action button)
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let actionIdentifier = response.actionIdentifier
        
        // Get the shared view model instance
        // Note: In a real app, you might use a more robust DI pattern
        NotificationCenter.default.post(
            name: NSNotification.Name("HandleNotificationAction"),
            object: nil,
            userInfo: ["actionIdentifier": actionIdentifier]
        )
        
        switch actionIdentifier {
        case "DRINK_ACTION":
            print("💧 User tapped 'Drink' - Adding 250ml")
            handleDrinkAction()
            
        case "IGNORE_ACTION":
            print("🚫 User tapped 'Ignore' - Incrementing badge")
            handleIgnoreAction()
            
        case UNNotificationDefaultActionIdentifier:
            // User tapped the notification body (not an action button)
            print("📱 User tapped notification body - Opening app and adding 250ml")
            handleDrinkAction()
            
        case UNNotificationDismissActionIdentifier:
            // User dismissed the notification (swiped away)
            print("👋 User dismissed notification")
            handleIgnoreAction()
            
        default:
            break
        }
        
        completionHandler()
    }
    
    // MARK: - Action Handlers
    
    /// Handle "Drink" action - Add 250ml and reset badge
    private func handleDrinkAction() {
        // Post notification to update view model
        NotificationCenter.default.post(
            name: NSNotification.Name("DrinkWaterFromNotification"),
            object: nil
        )
    }
    
    /// Handle "Ignore" action - Increment badge count
    private func handleIgnoreAction() {
        // Post notification to increment ignored count
        NotificationCenter.default.post(
            name: NSNotification.Name("IgnoreWaterReminder"),
            object: nil
        )
    }
}
