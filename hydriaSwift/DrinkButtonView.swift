import SwiftUI

struct DrinkButtonView: View {
    let action: () -> Void
    
    var body: some View {
        Button {
            // Haptic feedback
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
            
            // Execute parent action
            action()
        } label: {
            Text("Drink!")
        }
        .buttonStyle(PrimaryButtonStyle())
    }
}

#Preview {
    DrinkButtonView(action: {})
        .padding()
        .background(Color.backgroundGray)
}
