import SwiftUI

struct NameOnboardingView: View {
    @AppStorage("userFirstName") var userFirstName: String = ""

    let onBack: () -> Void
    let onNext: () -> Void

    @State private var nameInput: String = ""
    @FocusState private var isNameFocused: Bool
    @State private var animateIn = false

    private let completionProgress: CGFloat = 0.5

    var body: some View {
        VStack(spacing: 24) {
            navigationBar
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 8)
                .animation(.easeOut(duration: 0.4).delay(0.05), value: animateIn)

            VStack(alignment: .leading, spacing: 10) {
                Text("What's your name?")
                    .font(.hydriaCardTitle)
                    .foregroundColor(.textBlue)

                Text("This is how it will appear on the home screen")
                    .font(.hydriaSubtitle)
                    .foregroundColor(.textBlue)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(animateIn ? 1 : 0)
            .offset(y: animateIn ? 0 : 8)
            .animation(.easeOut(duration: 0.4).delay(0.12), value: animateIn)

            TextField("", text: $nameInput, prompt: Text("First name").foregroundColor(.textBlue.opacity(0.6)))
                .font(.hydriaLabel)
                .foregroundColor(.textBlue)
                .textFieldStyle(.plain)
                .autocapitalization(.words)
                .disableAutocorrection(true)
                .tint(.textBlue)
                .focused($isNameFocused)
                .padding(.vertical, 6)
                .background(Color.clear)
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 8)
                .animation(.easeOut(duration: 0.4).delay(0.2), value: animateIn)

            Spacer()
        }
        .padding(.horizontal, Layout.Padding.standard)
        .padding(.top, Layout.Padding.standard)
        .safeAreaInset(edge: .bottom) {
            Button {
                let trimmedName = nameInput.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmedName.isEmpty else { return }
                userFirstName = trimmedName
                onNext()
            } label: {
                Text("Set my name")
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(nameInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(nameInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1.0)
            .padding(.horizontal, Layout.Padding.standard)
            .padding(.vertical, 12)
            .background(Color.backgroundGray.opacity(0.9))
            .opacity(animateIn ? 1 : 0)
            .offset(y: animateIn ? 0 : 10)
            .animation(.easeOut(duration: 0.4).delay(0.28), value: animateIn)
        }
        .background(Color.backgroundGray)
        .onAppear {
            isNameFocused = true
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

            ProgressBarView(progress: completionProgress)
        }
        .padding(.horizontal, Layout.Padding.standard)
        .padding(.top, 4)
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
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: progress)
            }
        }
        .frame(height: Layout.Height.progressBar)
    }
}

#Preview {
    NameOnboardingView(onBack: {}, onNext: {})
}
