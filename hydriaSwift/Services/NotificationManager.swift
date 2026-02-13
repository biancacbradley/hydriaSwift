import Foundation
import UserNotifications
import UIKit

class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()
    
    @Published var permissionGranted = false
    
    // Notification messages
    private let messages = [
        "💧 Yo! Your water bottle misses you. Go take a sip.",
        "💧 Be a legend. Drink water. Your body will thank you.",
        "💧 Time to drink water and stay hydrated.",
        "💧 Hydration reminder. Take a moment to drink some water.",
        "🧠 Your brain is 75% water. Don’t let it run on empty, take a sip!",
        "💧Thirsty? That’s your cells asking for a refill.",
        "🍶 Sip! Sip! Sip!",
        "💧 You can’t run on vibes alone. Drink water.",
        "💧 Plot twist: You’re actually dehydrated. Go drink some water.",
        "💦 Tiny habit. Big impact. Take a sip now.",
        "💧 When was your last sip?",
        "🚰 This is a hydration intervention.",
        "💧 Your lips look like they’ve been hiking in the Sahara. Drink water.",
        "💧 Few more sips and I'll leave you alone...and hydrated",
    ]
    
    // Notification identifiers
    private let notificationCategoryIdentifier = "HYDRATION_REMINDER"
    private let drinkActionIdentifier = "DRINK_ACTION"
    private let ignoreActionIdentifier = "IGNORE_ACTION"
    
    override private init() {
        super.init()
        setupNotificationCategories()
        checkPermissionStatus()
    }
    
    // MARK: - Setup
    
    /// Setup notification categories with actions
    private func setupNotificationCategories() {
        // Define actions
        let drinkAction = UNNotificationAction(
            identifier: drinkActionIdentifier,
            title: "Drink 💧",
            options: [.foreground]
        )
        
        let ignoreAction = UNNotificationAction(
            identifier: ignoreActionIdentifier,
            title: "Ignore",
            options: [.destructive]
        )
        
        // Define category
        let category = UNNotificationCategory(
            identifier: notificationCategoryIdentifier,
            actions: [drinkAction, ignoreAction],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        
        // Register category
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }
    
    /// Check current permission status
    func checkPermissionStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.permissionGranted = settings.authorizationStatus == .authorized
            }
        }
    }
    
    // MARK: - Permission Request
    
    /// Request notification permission
    func requestPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                self.permissionGranted = granted
                completion(granted)
            }
            
            if let error = error {
                print("❌ Notification permission error: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Schedule Notifications
    
    /// Schedule first notification (2 minutes delay) + repeating notifications
    func scheduleNotifications(frequency: String, badgeCount: Int) {
        // Cancel existing notifications first
        cancelAllNotifications()
        
        // Schedule first notification (2 minutes from now)
        scheduleFirstNotification(badgeCount: badgeCount)
        
        // Schedule repeating notifications based on frequency
        scheduleRepeatingNotifications(frequency: frequency, badgeCount: badgeCount)
    }
    
    /// Schedule first notification with 2 minutes delay
    private func scheduleFirstNotification(badgeCount: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Hydria"
        content.body = getRandomMessage()
        content.sound = .default
        content.badge = NSNumber(value: badgeCount)
        content.categoryIdentifier = notificationCategoryIdentifier
        
        // Trigger after 2 minutes
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 120, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "hydration_first_reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Error scheduling first notification: \(error.localizedDescription)")
            } else {
                print("✅ First notification scheduled (2 minutes)")
            }
        }
    }
    
    /// Schedule repeating notifications based on frequency
    private func scheduleRepeatingNotifications(frequency: String, badgeCount: Int) {
        let interval = getIntervalFromFrequency(frequency)
        
        let content = UNMutableNotificationContent()
        content.title = "Hydria"
        content.body = getRandomMessage()
        content.sound = .default
        content.badge = NSNumber(value: badgeCount)
        content.categoryIdentifier = notificationCategoryIdentifier
        
        // Create repeating trigger
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: interval,
            repeats: true
        )
        
        let request = UNNotificationRequest(
            identifier: "hydration_repeating_reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Error scheduling repeating notification: \(error.localizedDescription)")
            } else {
                print("✅ Repeating notifications scheduled (every \(frequency))")
            }
        }
    }

    /// Refresh repeating notification content to reshuffle message
    func refreshRepeatingNotification(frequency: String, badgeCount: Int) {
        let interval = getIntervalFromFrequency(frequency)

        let content = UNMutableNotificationContent()
        content.title = "Hydria"
        content.body = getRandomMessage()
        content.sound = .default
        content.badge = NSNumber(value: badgeCount)
        content.categoryIdentifier = notificationCategoryIdentifier

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: interval,
            repeats: true
        )

        let request = UNNotificationRequest(
            identifier: "hydration_repeating_reminder",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Error refreshing repeating notification: \(error.localizedDescription)")
            } else {
                print("🔁 Repeating notification refreshed (every \(frequency))")
            }
        }
    }
    
    /// Update badge count for scheduled notifications
    func updateBadgeCount(_ count: Int) {
        UNUserNotificationCenter.current().setBadgeCount(count) { error in
            if let error = error {
                print("❌ Error updating badge: \(error.localizedDescription)")
            }
        }
    }
    
    /// Reset badge count to 0
    func resetBadgeCount() {
        UNUserNotificationCenter.current().setBadgeCount(0) { error in
            if let error = error {
                print("❌ Error resetting badge: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Cancel Notifications
    
    /// Cancel all scheduled notifications
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        resetBadgeCount()
        print("🗑️ All notifications cancelled")
    }
    
    // MARK: - Helper Methods
    
    /// Get random message from pool
    private func getRandomMessage() -> String {
        return messages.randomElement() ?? messages[0]
    }
    
    /// Convert frequency string to time interval (seconds)
    private func getIntervalFromFrequency(_ frequency: String) -> TimeInterval {
        switch frequency {
        case "15 minutes":
            return 15 * 60  // 900 seconds
        case "30 minutes":
            return 30 * 60  // 1800 seconds
        case "1 hour":
            return 60 * 60  // 3600 seconds
        case "2 hours":
            return 120 * 60  // 7200 seconds
        default:
            return 30 * 60  // Default: 30 minutes
        }
    }
    
    // MARK: - Testing & Debug
    
    /// Get pending notifications count (for debugging)
    func getPendingNotificationsCount(completion: @escaping (Int) -> Void) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            completion(requests.count)
        }
    }
}
