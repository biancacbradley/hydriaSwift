import Foundation
import Combine

class HydrationViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var currentIntake: Double = 0.0
    @Published var dailyGoal: Double = 2500.0
    @Published var dailyAveragePercentage: Double = 0.0
    @Published var averageVolume: Double = 0.0
    
    // MARK: - User Settings
    @Published var userName: String = "Bianca"
    @Published var userEmail: String = "bianca@gmail.com"
    @Published var userWeight: Int = 47
    
    // MARK: - Alert Settings
    @Published var reminderEnabled: Bool = false
    @Published var selectedFrequency: String = "15 minutes"
    @Published var blockAppsEnabled: Bool = false
    @Published var ignoredNotificationCount: Int = 0
    @Published var notificationPermissionGranted: Bool = false

    // MARK: - Intake Undo
    @Published private(set) var lastDrinkAmount: Double? = nil
    
    // MARK: - Weekly Data
    @Published var weeklyLevels: [Double] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0] // Percentages for Sun-Sat
    
    // MARK: - Computed Properties
    var progressPercentage: Double {
        guard dailyGoal > 0 else { return 0 }
        return min(currentIntake / dailyGoal, 1.0)
    }
    
    // MARK: - Defaults
    private enum Defaults {
        static let dailyGoal: Double = 2500.0
        static let userName = "Bianca"
        static let userEmail = "bianca@gmail.com"
        static let userWeight: Int = 47
        static let selectedFrequency = "15 minutes"
        static let weeklyLevels = Array(repeating: 0.0, count: 7)
    }

    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let defaultDrinkAmount: Double = 25.0 // ml
    private let weeklyResetWeekdayKey = "weeklyResetWeekday"
    
    // MARK: - Initialization
    init() {
        loadData()
        setupBindings()
        setupNotificationObservers()
    }
    
    // MARK: - Public Methods
    
    /// Add water intake (default 25ml)
    func addWaterIntake(amount: Double? = nil) {
        let drinkAmount = amount ?? defaultDrinkAmount
        lastDrinkAmount = drinkAmount
        currentIntake += drinkAmount
        
        // Reset ignored notification count when user drinks
        resetIgnoredCount()
        
        saveData()
        updateStatistics()
        updateWeeklyLevels()
    }
    
    /// Update daily goal
    func updateDailyGoal(_ newGoal: Double) {
        dailyGoal = min(newGoal, 4000)
        saveData()
    }
    
    /// Reset daily intake (call at midnight)
    func resetDailyIntake() {
        currentIntake = 0.0
        lastDrinkAmount = nil
        saveData()
        updateWeeklyLevels()
    }

    /// Reset all app data to defaults.
    func resetToDefaults() {
        currentIntake = 0.0
        dailyGoal = Defaults.dailyGoal
        dailyAveragePercentage = 0.0
        averageVolume = 0.0

        userName = Defaults.userName
        userEmail = Defaults.userEmail
        userWeight = Defaults.userWeight

        reminderEnabled = false
        selectedFrequency = Defaults.selectedFrequency
        blockAppsEnabled = false
        ignoredNotificationCount = 0
        notificationPermissionGranted = false

        weeklyLevels = Defaults.weeklyLevels
        NotificationManager.shared.resetBadgeCount()
        lastDrinkAmount = nil

        saveData()
        updateStatistics()
    }

    /// Clear hydration progress and weekly tracking.
    func clearHydrationProgress() {
        currentIntake = 0.0
        dailyAveragePercentage = 0.0
        averageVolume = 0.0
        weeklyLevels = Defaults.weeklyLevels
        ignoredNotificationCount = 0
        NotificationManager.shared.resetBadgeCount()
        lastDrinkAmount = nil

        saveData()
        updateStatistics()
    }

    /// Undo the last drink action if available.
    func undoLastDrink() {
        guard let lastDrinkAmount, lastDrinkAmount > 0 else { return }
        currentIntake = max(0.0, currentIntake - lastDrinkAmount)
        self.lastDrinkAmount = nil
        saveData()
        updateStatistics()
        updateWeeklyLevels()
    }
    
    // MARK: - Private Methods
    
    private func setupBindings() {
        // Watch for changes in current intake
        $currentIntake
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateStatistics()
            }
            .store(in: &cancellables)
        
        // Watch for alert settings changes
        $reminderEnabled
            .dropFirst()
            .sink { [weak self] isEnabled in
                self?.saveData()
                self?.handleReminderToggle(isEnabled)
            }
            .store(in: &cancellables)
        
        $selectedFrequency
            .dropFirst()
            .sink { [weak self] frequency in
                self?.saveData()
                // Reschedule notifications when frequency changes
                if self?.reminderEnabled == true {
                    self?.scheduleNotifications()
                }
            }
            .store(in: &cancellables)
        
        $blockAppsEnabled
            .dropFirst()
            .sink { [weak self] _ in
                self?.saveData()
            }
            .store(in: &cancellables)
        
        // Schedule midnight reset
        scheduleMidnightReset()
    }
    
    // MARK: - Notification Observers
    
    private func setupNotificationObservers() {
        // Observe "Drink" action from notification
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("DrinkWaterFromNotification"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.addWaterFromNotification()
        }
        
        // Observe "Ignore" action from notification
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("IgnoreWaterReminder"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.incrementIgnoredCount()
        }
    }
    
    // MARK: - Notification Methods
    
    /// Handle reminder toggle on/off
    private func handleReminderToggle(_ isEnabled: Bool) {
        if isEnabled {
            // Request permission and schedule notifications
            NotificationManager.shared.requestPermission { [weak self] granted in
                guard let self = self else { return }
                self.notificationPermissionGranted = granted
                
                if granted {
                    self.scheduleNotifications()
                } else {
                    // Permission denied - turn off toggle
                    DispatchQueue.main.async {
                        self.reminderEnabled = false
                    }
                }
            }
        } else {
            // Cancel all notifications
            NotificationManager.shared.cancelAllNotifications()
            resetIgnoredCount()
        }
    }
    
    /// Schedule notifications based on current settings
    private func scheduleNotifications() {
        NotificationManager.shared.scheduleNotifications(
            frequency: selectedFrequency,
            badgeCount: ignoredNotificationCount
        )
    }
    
    /// Add water from notification action (25ml)
    func addWaterFromNotification() {
        addWaterIntake(amount: defaultDrinkAmount)
        // Badge is already reset in addWaterIntake()
        refreshNotificationMessageIfNeeded()
        print("💧 Added 250ml from notification")
    }
    
    /// Increment ignored notification count
    func incrementIgnoredCount() {
        ignoredNotificationCount += 1
        NotificationManager.shared.updateBadgeCount(ignoredNotificationCount)
        refreshNotificationMessageIfNeeded()
        saveData()
        print("🔔 Ignored count: \(ignoredNotificationCount)")
    }
    
    /// Reset ignored notification count
    private func resetIgnoredCount() {
        ignoredNotificationCount = 0
        NotificationManager.shared.resetBadgeCount()
        saveData()
        print("✨ Ignored count reset")
    }

    /// Reshuffle notification message after user interaction
    private func refreshNotificationMessageIfNeeded() {
        guard reminderEnabled else { return }
        NotificationManager.shared.refreshRepeatingNotification(
            frequency: selectedFrequency,
            badgeCount: ignoredNotificationCount
        )
    }
    
    private func updateStatistics() {
        // Calculate daily average percentage
        if dailyGoal > 0 {
            dailyAveragePercentage = (currentIntake / dailyGoal) * 100
        }
        
        // Calculate average volume (simplified - in real app, calculate from history)
        averageVolume = currentIntake
    }
    
    private func updateWeeklyLevels() {
        let didReset = handleWeeklyResetIfNeeded()
        if didReset {
            saveData()
        }

        // Get current day of week (0 = Sunday, 6 = Saturday)
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: Date()) - 1 // Adjust to 0-based
        
        // Update today's percentage
        if dailyGoal > 0 {
            let percentage = min((currentIntake / dailyGoal) * 100, 100)
            weeklyLevels[weekday] = percentage
        }
    }

    /// Refresh weekly cycle (used by views to trigger backend day checks)
    func refreshWeeklyCycle() {
        updateWeeklyLevels()
    }
    
    private func scheduleMidnightReset() {
        // Schedule a timer to reset at midnight
        Timer.publish(every: 60, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.checkForMidnight()
            }
            .store(in: &cancellables)
    }
    
    private func checkForMidnight() {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.hour, .minute], from: now)
        
        if components.hour == 0 && components.minute == 0 {
            resetDailyIntake()
        }
    }

    /// Reset weekly levels when the week cycles on Sunday.
    private func handleWeeklyResetIfNeeded(referenceDate: Date = Date()) -> Bool {
        let calendar = Calendar.current
        let todayWeekday = calendar.component(.weekday, from: referenceDate) // 1 = Sunday
        let lastWeekday = UserDefaults.standard.integer(forKey: weeklyResetWeekdayKey)

        if lastWeekday == 0 {
            UserDefaults.standard.set(todayWeekday, forKey: weeklyResetWeekdayKey)
            return false
        }

        var didReset = false
        if todayWeekday == 1 && lastWeekday != 1 {
            weeklyLevels = Defaults.weeklyLevels
            didReset = true
        }

        if lastWeekday != todayWeekday {
            UserDefaults.standard.set(todayWeekday, forKey: weeklyResetWeekdayKey)
        }

        return didReset
    }
    
    // MARK: - Data Persistence
    
    private func saveData() {
        UserDefaults.standard.set(currentIntake, forKey: "currentIntake")
        UserDefaults.standard.set(dailyGoal, forKey: "dailyGoal")
        UserDefaults.standard.set(Date(), forKey: "lastSaveDate")
        UserDefaults.standard.set(userName, forKey: "userName")
        UserDefaults.standard.set(userEmail, forKey: "userEmail")
        UserDefaults.standard.set(userWeight, forKey: "userWeight")
        UserDefaults.standard.set(reminderEnabled, forKey: "reminderEnabled")
        UserDefaults.standard.set(selectedFrequency, forKey: "selectedFrequency")
        UserDefaults.standard.set(blockAppsEnabled, forKey: "blockAppsEnabled")
        UserDefaults.standard.set(weeklyLevels, forKey: "weeklyLevels")
        UserDefaults.standard.set(ignoredNotificationCount, forKey: "ignoredNotificationCount")
    }
    
    private func loadData() {
        // Load saved data
        currentIntake = UserDefaults.standard.double(forKey: "currentIntake")
        let savedGoal = UserDefaults.standard.double(forKey: "dailyGoal")
        if savedGoal > 0 {
            dailyGoal = savedGoal
        } else {
            dailyGoal = Defaults.dailyGoal
        }
        
        // Load user settings
        if let savedName = UserDefaults.standard.string(forKey: "userName") {
            userName = savedName
        } else {
            userName = Defaults.userName
        }
        if let savedEmail = UserDefaults.standard.string(forKey: "userEmail") {
            userEmail = savedEmail
        } else {
            userEmail = Defaults.userEmail
        }
        let savedWeight = UserDefaults.standard.integer(forKey: "userWeight")
        if savedWeight > 0 {
            userWeight = savedWeight
        } else {
            userWeight = Defaults.userWeight
        }
        
        // Load alert settings
        reminderEnabled = UserDefaults.standard.bool(forKey: "reminderEnabled")
        if let savedFrequency = UserDefaults.standard.string(forKey: "selectedFrequency") {
            selectedFrequency = savedFrequency
        } else {
            selectedFrequency = Defaults.selectedFrequency
        }
        blockAppsEnabled = UserDefaults.standard.bool(forKey: "blockAppsEnabled")
        ignoredNotificationCount = UserDefaults.standard.integer(forKey: "ignoredNotificationCount")
        
        // Load weekly data
        if let savedWeeklyLevels = UserDefaults.standard.array(forKey: "weeklyLevels") as? [Double] {
            weeklyLevels = savedWeeklyLevels
        } else {
            weeklyLevels = Defaults.weeklyLevels
        }
        
        // Update today's level on launch
        updateWeeklyLevels()
        
        // Check if we need to reset (new day)
        if let lastSaveDate = UserDefaults.standard.object(forKey: "lastSaveDate") as? Date {
            let calendar = Calendar.current
            if !calendar.isDateInToday(lastSaveDate) {
                resetDailyIntake()
            }
        }
        
        updateStatistics()
    }
}

// MARK: - Async/Await Extensions
extension HydrationViewModel {
    /// Async version of adding water intake
    @MainActor
    func addWaterIntakeAsync(amount: Double? = nil) async {
        let drinkAmount = amount ?? defaultDrinkAmount
        lastDrinkAmount = drinkAmount
        currentIntake += drinkAmount
        saveData()
        updateStatistics()
    }
    
    /// Fetch historical data (placeholder for future API integration)
    @MainActor
    func fetchHistoricalDataAsync() async throws -> [HydrationRecord] {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Return mock data for now
        return []
    }
}

// MARK: - Supporting Models
struct HydrationRecord: Identifiable {
    let id: UUID
    let date: Date
    let amount: Double
    let goal: Double
    
    init(id: UUID = UUID(), date: Date, amount: Double, goal: Double) {
        self.id = id
        self.date = date
        self.amount = amount
        self.goal = goal
    }
}

