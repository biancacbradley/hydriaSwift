import SwiftUI

struct NotificationOnboardingView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @Binding var progress: CGFloat

    let onBack: () -> Void
    let onReminderSelected: () -> Void

    @State private var animateIn = false
    @State private var didTriggerCompletion = false

    // Frequency options (match AlertsView)
    enum ReminderFrequency: String, CaseIterable {
        case fifteenMin = "15 minutes"
        case thirtyMin = "30 minutes"
        case fortyFiveMin = "45 minutes"
        case oneHour = "1 hour"
        case ninetyMin = "90 minutes"
        case twoHours = "2 hours"
    }

    var body: some View {
        VStack(spacing: 24) {
            navigationBar
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 8)
                .animation(.easeOut(duration: 0.4).delay(0.05), value: animateIn)

            VStack(alignment: .leading, spacing: 10) {
                Text("Alow notifications")
                    .font(.hydriaCardTitle)
                    .foregroundColor(.textBlue)

                Text("Get notified and remember to drink water")
                    .font(.hydriaSubtitle)
                    .foregroundColor(.textBlue)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(animateIn ? 1 : 0)
            .offset(y: animateIn ? 0 : 8)
            .animation(.easeOut(duration: 0.4).delay(0.12), value: animateIn)

            reminderSection
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 8)
                .animation(.easeOut(duration: 0.4).delay(0.2), value: animateIn)

            Spacer()
        }
        .padding(.horizontal, Layout.Padding.standard)
        .padding(.top, Layout.Padding.standard)
        .safeAreaInset(edge: .bottom) {
            Button {
                triggerCompletionIfNeeded()
            } label: {
                Text("Set my reminder")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, Layout.Padding.standard)
            .padding(.vertical, 12)
            .background(Color.backgroundGray.opacity(0.9))
            .opacity(animateIn ? 1 : 0)
            .offset(y: animateIn ? 0 : 10)
            .animation(.easeOut(duration: 0.4).delay(0.28), value: animateIn)
        }
        .background(Color.backgroundGray)
        .onAppear {
            animateIn = true
        }
    }

    private var navigationBar: some View {
        HStack(spacing: 12) {
            Button {
                onBack()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.textBlue)
            }
            .buttonStyle(IconButtonStyle())

            ProgressBarView(progress: progress)
        }
        .padding(.horizontal, Layout.Padding.standard)
        .padding(.top, 4)
    }

    // MARK: - Reminder Section (from AlertsView)
    @ViewBuilder
    private var reminderSection: some View {
        VStack(spacing: 20) {
            // Main card with border
            VStack(alignment: .leading, spacing: 20) {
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
                }
            }
            .padding(26)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 31)
                    .stroke(Color.statsBorder, lineWidth: 1.2)
            )
            .cornerRadius(31)

            // Info message (only shown when enabled)
            if viewModel.reminderEnabled {
                HStack {
                    Text(reminderMessage)
                        .font(.custom("Quicksand-SemiBold", size: 14))
                        .foregroundColor(Color(hex: "#8c8c8d"))
                        .lineSpacing(1.5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 27)
                .padding(.vertical, 21)
                .background(Color(hex: "#e8f5ff"))
                .cornerRadius(26)
            }
        }
    }

    // MARK: - Frequency Chip (from AlertsView)
    @ViewBuilder
    private func frequencyChip(_ frequency: ReminderFrequency) -> some View {
        let isSelected = viewModel.selectedFrequency == frequency.rawValue

        Button(action: {
            viewModel.selectedFrequency = frequency.rawValue
            triggerCompletionIfNeeded()
        }) {
            Text(frequency.rawValue)
                .font(.custom(isSelected ? "Quicksand-Bold" : "Quicksand-SemiBold", size: 13.362))
                .foregroundColor(isSelected ? .white : Color(hex: "#778191"))
                .padding(.horizontal, 13.362)
                .padding(.vertical, 13.362)
                .frame(width: 97.54, height: 52)
                .background(isSelected ? Color.textBlue : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 33.404)
                        .stroke(isSelected ? Color.clear : Color(hex: "#e4e6e7"), lineWidth: 1)
                )
                .cornerRadius(33.404)
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: - Reminder Message (from AlertsView)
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

    private func triggerCompletionIfNeeded() {
        guard !didTriggerCompletion else { return }
        didTriggerCompletion = true
        progress = 1.0
        onReminderSelected()
    }
}

private struct ProgressBarView: View {
    let progress: CGFloat

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: Layout.CornerRadius.progressBar)
                    .fill(Color.progressBackground)
                    .frame(height: Layout.Height.progressBar)

                RoundedRectangle(cornerRadius: Layout.CornerRadius.progressBar)
                    .fill(Color.progressBlue)
                    .frame(
                        width: geometry.size.width * min(max(progress, 0), 1),
                        height: Layout.Height.progressBar
                    )
                    .animation(
                        progress >= 1
                            ? .easeOut(duration: 0.8)
                            : .spring(response: 0.5, dampingFraction: 0.7),
                        value: progress
                    )

            }
        }
        .frame(height: Layout.Height.progressBar)
    }
}

#Preview {
    NotificationOnboardingView(
        viewModel: HydrationViewModel(),
        progress: .constant(0.5),
        onBack: {},
        onReminderSelected: {}
    )
}
