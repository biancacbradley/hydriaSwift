import SwiftUI

struct NameOnboardingView: View {
    @AppStorage("userFirstName") var userFirstName: String = ""
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false

    @State private var nameInput: String = ""

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Text("Welcome 👋")
                .font(.largeTitle)
                .bold()

            Text("What should we call you?")
                .foregroundColor(.secondary)

            TextField("First name", text: $nameInput)
                .textFieldStyle(.roundedBorder)
                .autocapitalization(.words)
                .disableAutocorrection(true)
                .padding(.horizontal)
                
            Button {
                userFirstName = nameInput.trimmingCharacters(in: .whitespaces)
                hasCompletedOnboarding = true
            } label: {
                Text("Continue")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(nameInput.isEmpty ? Color.gray.opacity(0.4) : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(22)
            }
            .disabled(nameInput.isEmpty)
            .padding(.horizontal)

            Spacer()
        }
        .padding()
    }
}
