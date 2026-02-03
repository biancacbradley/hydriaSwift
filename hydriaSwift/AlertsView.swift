import SwiftUI

struct AlertsView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @Environment(\.dismiss) var dismiss
    
    // Frequency options
    enum ReminderFrequency: String, CaseIterable {
        case fifteenMin = "15 min"
        case thirtyMin = "30 min"
        case fortyFiveMin = "45 min"
        case oneHour = "1 hour"
        case ninetyMin = "90 min"
        case twoHours = "2 hours"
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                Text("Alert")
                    .font(.custom("Quicksand-Bold", size: 24))
                    .foregroundColor(Color.textBlue)
                    .padding(.top, 38)
                    .padding(.bottom, 24)
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Enable Reminder Section
                        reminderSection
                        
                        // Block Apps Section
                        blockAppsSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 37)
                }
            }
        }
    }
    
    // MARK: - Reminder Section
    @ViewBuilder
    private var reminderSection: some View {
        VStack(spacing: 20) {
            // Main card with border
            VStack(alignment: .leading, spacing: 0) {
                // Toggle and description
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Enable reminder")
                            .font(.custom("Quicksand-Bold", size: 20))
                            .foregroundColor(Color.textBlue)
                        
                        Spacer()
                        
                        // Toggle
                        Toggle("", isOn: $viewModel.reminderEnabled)
                            .labelsHidden()
                            .toggleStyle(CustomToggleStyle())
                    }
                    
                    Text(viewModel.reminderEnabled ? "Select frequency" : "Enable to select frequency")
                        .font(.custom("Quicksand-Medium", size: 14))
                        .foregroundColor(Color(hex: "#8c8c8d"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .animation(.easeInOut(duration: 0.2), value: viewModel.reminderEnabled)
                }
                
                // Frequency options (only shown when enabled)
                if viewModel.reminderEnabled {
                    VStack(spacing: 12.8) {
                        // First row
                        HStack(spacing: 12.8) {
                            frequencyChip(.fifteenMin)
                            frequencyChip(.thirtyMin)
                            frequencyChip(.fortyFiveMin)
                        }
                        
                        // Second row
                        HStack(spacing: 12.8) {
                            frequencyChip(.oneHour)
                            frequencyChip(.ninetyMin)
                            frequencyChip(.twoHours)
                        }
                    }
                    .padding(.top, 20)
                }
            }
            .padding(26) //this changes the enabled card padding
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 36)
                    .stroke(Color.statsBorder, lineWidth: 1.5)
            )
            .cornerRadius(36)
            .animation(.hydriaSpring, value: viewModel.reminderEnabled)
            
            // Info message (only shown when enabled)
            if viewModel.reminderEnabled {
                HStack {
                    Text(reminderMessage)
                        .font(.custom("Quicksand-SemiBold", size: 14))
                        .foregroundColor(Color(hex: "#8c8c8d"))
                        .lineSpacing(1.5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 26)
                .padding(.vertical, 21)
                .background(Color(hex: "#e8f5ff"))
                .cornerRadius(26)
            }
        }
    }
    
    // MARK: - Block Apps Section
    @ViewBuilder
    private var blockAppsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                // Title with lock icon
                HStack(spacing: 10) {
                    Text("Block apps")
                        .font(.custom("Quicksand-Bold", size: 20))
                        .foregroundColor(Color(hex: "#808080"))
                    
                    Image(systemName: "lock.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#808080"))
                }
                
                Spacer()
                
                // Toggle
                Toggle("", isOn: $viewModel.blockAppsEnabled)
                    .labelsHidden()
                    .toggleStyle(CustomToggleStyle(activeColor: Color(hex: "#808080")))
            }
            
            Text("A pop up screen will appear, and an action from the user is required")
                .font(.custom("Quicksand-Medium", size: 14))
                .foregroundColor(Color(hex: "#8c8c8d"))
                .lineSpacing(1.5)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(26)
        .background(Color(hex: "#f8f8f8"))
        .cornerRadius(36)
    }
    
    // MARK: - Frequency Chip
    @ViewBuilder
    private func frequencyChip(_ frequency: ReminderFrequency) -> some View {
        let isSelected = viewModel.selectedFrequency == frequency.rawValue
        
        Button(action: {
            viewModel.selectedFrequency = frequency.rawValue
        }) {
            Text(frequency.rawValue)
                .font(.custom(isSelected ? "Quicksand-Bold" : "Quicksand-SemiBold", size: 13.362))
                .foregroundColor(isSelected ? .white : Color(hex: "#778191"))
                .padding(.horizontal, 13.362)
                .padding(.vertical, 13.362)
                .frame(width: 97.54, height: 52)
                .background(isSelected ? Color.textBlue : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 36)
                        .stroke(isSelected ? Color.clear : Color(hex: "#e4e6e7"), lineWidth: 1)
                )
                .cornerRadius(36)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Reminder Message
    private var reminderMessage: AttributedString {
        var text = AttributedString("You'll receive a friendly reminder every ")
        text.font = .custom("Quicksand-SemiBold", size: 14)
        text.foregroundColor = Color(hex: "#8c8c8d")
        
        var frequency = AttributedString(viewModel.selectedFrequency)
        frequency.font = .custom("Quicksand-Bold", size: 14)
        frequency.foregroundColor = Color.textBlue
        
        var ending = AttributedString(" to help you stay hydrated.")
        ending.font = .custom("Quicksand-SemiBold", size: 14)
        ending.foregroundColor = Color(hex: "#8c8c8d")
        
        return text + frequency + ending
    }
}

// MARK: - Custom Toggle Style
struct CustomToggleStyle: ToggleStyle {
    var activeColor: Color = Color(red: 56/255, green: 64/255, blue: 78/255) // textBlue
    
    func makeBody(configuration: Configuration) -> some View {
        Button(action: {
            configuration.isOn.toggle()
        }) {
            ZStack {
                // Background capsule
                Capsule()
                    .fill(configuration.isOn ? activeColor : Color(hex: "#808080"))
                    .frame(width: 39.103, height: 22.705)
                
                // Knob
                Circle()
                    .fill(Color(hex: "#f6f6f6"))
                    .frame(width: 17.659, height: 17.659)
                    .offset(x: configuration.isOn ? 9.192 : -9.192)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    AlertsView(viewModel: HydrationViewModel())
}
