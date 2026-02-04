import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @Environment(\.dismiss) var dismiss

    // Persistent name
    @AppStorage("userFirstName") private var userFirstName: String = ""

    @State private var email: String = ""
    @State private var dailyGoalInput: String = ""
    @State private var weightInput: String = ""
    @State private var activeAlert: SettingsAlert?

    @FocusState private var focusedField: Field?

    enum Field {
        case displayName, email, goal, weight
    }

    private enum SettingsAlert: Identifiable {
        case resetAppData
        case clearLocalData

        var id: String {
            switch self {
            case .resetAppData:
                return "resetAppData"
            case .clearLocalData:
                return "clearLocalData"
            }
        }
    }

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            NavigationStack {
                VStack(spacing: 0) {

                // MARK: - Header
                Text("Settings")
                    .font(.custom("Quicksand-Bold", size: 24))
                    .foregroundColor(Color.textBlue)
                    .padding(.top, 38)
                    .padding(.bottom, 22)

                // MARK: - Scrollable Content
                ScrollView {
                    VStack(spacing: 28) {

                        // GENERAL
                        settingsSection(
                            title: "GENERAL",
                            backgroundColor: Color(hex: "#f8f8f8")
                        ) {
                            VStack(spacing: 20) {
                                settingRow(
                                    icon: "person.fill",
                                    title: "Display name",
                                    value: userFirstName.isEmpty ? "Name" : userFirstName,
                                    isEditable: true
                                ) {
                                    focusedField = .displayName
                                }

                                Divider().background(Color(hex: "#e0e0e0"))

                                settingRow(
                                    icon: "envelope.fill",
                                    title: "Email",
                                    value: email.isEmpty ? "bianca@gmail.com" : email,
                                    isEditable: true
                                ) {
                                    focusedField = .email
                                }
                            }
                        }

                        // DAILY GOAL
                        settingsSection(
                            title: "DAILY GOAL",
                            backgroundColor: Color(hex: "#f5f9ff")
                        ) {
                            VStack(spacing: 20) {
                                settingRow(
                                    icon: "flag",
                                    title: "Current goal",
                                    value: "\(dailyGoalInput.isEmpty ? String(Int(viewModel.dailyGoal)) : dailyGoalInput) ml",
                                    isEditable: false
                                ) {
                                    focusedField = .goal
                                }

                                Divider().background(Color(hex: "#e0e0e0"))

                                settingRow(
                                    icon: "scalemass",
                                    title: "Weight",
                                    value: "\(weightInput.isEmpty ? "47" : weightInput) kg",
                                    isEditable: false
                                ) {
                                    focusedField = .weight
                                }
                            }
                        }

                        // ACCOUNT
                        settingsSection(
                            title: "ACCOUNT",
                            backgroundColor: Color(hex: "#fff6f6")
                        ) {
                            VStack(spacing: 20) {
                                accountRow(
                                    icon: "arrow.trianglehead.counterclockwise",
                                    title: "Reset app data",
                                    titleColor: Color(hex: "#111928"),
                                    iconColor: Color(hex: "#a3acb8")
                                ) {
                                    activeAlert = .resetAppData
                                }

                                accountRow(
                                    icon: "trash.fill",
                                    title: "Clear local data",
                                    titleColor: Color(hex: "#eb3d09"),
                                    iconColor: Color(hex: "#b3261e")
                                ) {
                                    activeAlert = .clearLocalData
                                }
                            }
                        }

                        // Privacy Policy
                        NavigationLink(destination: PrivacyPolicyView()) {
                            Text("Privacy Policy")
                                .font(.caption)
                                .foregroundColor(Color(hex: "#131313"))
                                .underline()
                        }
                    }
                    .padding(.horizontal, 21)
                    .padding(.bottom, 60) // 👈 breathing room above home indicator
                }
                .background(Color.white)                // 👈 ScrollView owns background
                .ignoresSafeArea(edges: .bottom)         // 👈 Paints safe area
                .scrollContentBackground(.hidden)
               
            }
                .background(Color.white)

                // Hidden keyboard fields
                hiddenTextFields
            }
        }
        .alert(item: $activeAlert) { alert in
            switch alert {
            case .resetAppData:
                return Alert(
                    title: Text("Reset App Data"),
                    message: Text("This will reset the app to its initial state. This action cannot be undone."),
                    primaryButton: .destructive(Text("Reset")) {
                        resetAppData()
                    },
                    secondaryButton: .cancel()
                )
            case .clearLocalData:
                return Alert(
                    title: Text("Clear Local Data"),
                    message: Text("This will remove all locally stored data from this device."),
                    primaryButton: .destructive(Text("Clear")) {
                        clearLocalData()
                    },
                    secondaryButton: .cancel()
                )
            }
        }
        .onAppear {
            loadSettings()
            if !userFirstName.isEmpty {
                viewModel.userName = userFirstName
            }
        }
    }
    
    // MARK: - Section Builder
    @ViewBuilder
    private func settingsSection<Content: View>(
        title: String,
        backgroundColor: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "#9f9f9f"))
                .padding(.leading, 10)
            
            VStack(spacing: 0) {
                content()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 31)
            .background(backgroundColor)
            .cornerRadius(31)
        }
    }
    
    // MARK: - Setting Row (for General and Daily Goal)
    @ViewBuilder
    private func settingRow(
        icon: String,
        title: String,
        value: String,
        isEditable: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                // Icon and Title
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(Color(hex: "#a3acb8"))
                        .frame(width: 28, height: 28)
                    
                    Text(title)
                        .font(.custom("Quicksand-Bold", size: 14))
                        .foregroundColor(Color.textBlue)
                }
                
                Spacer()
                
                // Value and Edit Icon
                HStack(spacing: 10) {
                    Text(value)
                        .font(.custom("Quicksand-Medium", size: 14))
                        .foregroundColor(Color(hex: "#9f9f9f"))
                        .multilineTextAlignment(.trailing)
                    
                    if isEditable {
                        Image(systemName: "pencil")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#9f9f9f"))
                    }
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Account Row
    @ViewBuilder
    private func accountRow(
        icon: String,
        title: String,
        titleColor: Color,
        iconColor: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                // Icon and Title
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(iconColor)
                        .frame(width: 26, height: 26)
                    
                    Text(title)
                        .font(.custom("Quicksand-Bold", size: 14))
                        .foregroundColor(titleColor)
                }
                
                Spacer()
                
                // Chevron
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(Color.textBlue)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Hidden Text Fields
    @ViewBuilder
    private var hiddenTextFields: some View {
        VStack {
            TextField("", text: $userFirstName)
                .focused($focusedField, equals: .displayName)
                .onChange(of: userFirstName) { _, newValue in
                    // Limit to 12 characters
                    if newValue.count > 12 {
                        userFirstName = String(newValue.prefix(12))
                    }
                }
                .onChange(of: focusedField) { oldValue, newValue in
                    // STEP 3: Save when user leaves the field
                    if oldValue == .displayName,
                       newValue != .displayName,
                       !userFirstName.isEmpty {

                        viewModel.userName = userFirstName
                    }
                }
                .keyboardType(.default)
                .textContentType(.name)
                .frame(width: 0, height: 0)
                .opacity(0)
            
            // Email Field
            TextField("", text: $email)
                .focused($focusedField, equals: .email)
                .onChange(of: focusedField) { oldValue, newValue in
                    // Save when user leaves the field
                    if oldValue == .email && newValue != .email && !email.isEmpty {
                        viewModel.userEmail = email
                    }
                }
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .autocapitalization(.none)
                .frame(width: 0, height: 0)
                .opacity(0)
            
            // Daily Goal Field
            TextField("", text: $dailyGoalInput)
                .focused($focusedField, equals: .goal)
                .keyboardType(.numberPad)
                .onChange(of: dailyGoalInput) { _, newValue in
                    if let goal = Double(newValue), goal > 0 {
                        viewModel.updateDailyGoal(goal)
                    }
                }
                .frame(width: 0, height: 0)
                .opacity(0)
            
            // Weight Field
            TextField("", text: $weightInput)
                .focused($focusedField, equals: .weight)
                .onChange(of: focusedField) { oldValue, newValue in
                    // Save when user leaves the field
                    if oldValue == .weight && newValue != .weight {
                        if let weight = Int(weightInput), weight > 0 {
                            viewModel.userWeight = weight
                        }
                    }
                }
                .keyboardType(.numberPad)
                .frame(width: 0, height: 0)
                .opacity(0)
        }
    }
    
    // MARK: - Helper Methods
    private func loadSettings() {
        userFirstName = viewModel.userName
        email = viewModel.userEmail
        dailyGoalInput = String(Int(viewModel.dailyGoal))
        weightInput = String(viewModel.userWeight)
    }

    private func resetAppData() {
        viewModel.resetToDefaults()
        loadSettings()
    }

    private func clearLocalData() {
        viewModel.clearHydrationProgress()
        loadSettings()
    }
}

#Preview {
    SettingsView(viewModel: HydrationViewModel())
}
