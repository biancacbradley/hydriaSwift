import SwiftUI

struct OnboardingCoordinatorView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @StateObject private var viewModel = HydrationViewModel()

    @State private var step: Step = .welcome
    @State private var isForward = true
    @State private var showMain = false
    @State private var notificationProgress: CGFloat = 0.5

    enum Step {
        case welcome
        case name
        case notifications
    }

    var body: some View {
        ZStack {
            if showMain || hasCompletedOnboarding {
                ContentView()
                    .transition(.opacity)
            } else {
                onboardingView
                    .transition(showMain ? .opacity : transition)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: showMain || hasCompletedOnboarding)
        .animation(.easeInOut(duration: 0.35), value: step)
    }

    @ViewBuilder
    private var onboardingView: some View {
        switch step {
        case .welcome:
            WelcomeScreenView {
                goForward(to: .name)
            }
        case .name:
            NameOnboardingView(
                onBack: { goBack(to: .welcome) },
                onNext: { goForwardToNotifications() }
            )
        case .notifications:
            NotificationOnboardingView(
                viewModel: viewModel,
                progress: $notificationProgress,
                onBack: { goBack(to: .name) },
                onReminderSelected: { completeOnboarding() }
            )
        }
    }

    private var transition: AnyTransition {
        if isForward {
            return .asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading))
        }
        return .asymmetric(insertion: .move(edge: .leading), removal: .move(edge: .trailing))
    }

    private func goForward(to nextStep: Step) {
        isForward = true
        withAnimation(.easeInOut(duration: 0.35)) {
            step = nextStep
        }
    }

    private func goForwardToNotifications() {
        notificationProgress = 0.5
        goForward(to: .notifications)
    }

    private func goBack(to previousStep: Step) {
        isForward = false
        withAnimation(.easeInOut(duration: 0.35)) {
            step = previousStep
        }
    }

    private func completeOnboarding() {
        guard !showMain else { return }
        withAnimation(.easeInOut(duration: 0.35)) {
            showMain = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            hasCompletedOnboarding = true
        }
    }
}

#Preview {
    OnboardingCoordinatorView()
}
