import SwiftUI

// MARK: - Animation Configuration (Easy to customize!)
struct EditModalAnimation {
    // Main animation settings
    var duration: Double = 0.4           // Overall transition duration
    var springResponse: Double = 0.6     // Spring animation response (lower = faster)
    var dampingFraction: Double = 0.7    // Bounce amount (lower = more bouncy, 1.0 = no bounce)
    
    // Button tap animation
    var buttonResponse: Double = 0.3     // Button press animation speed
    var buttonDamping: Double = 0.6      // Button bounce amount
    
    // Increment step
    var goalStep: Double = 250           // Amount to increment/decrement (ml)
}

struct DailyGoalEditView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @Binding var isPresented: Bool
    @State private var editableGoal: Double
    
    // Animation configuration (easily editable)
    var animation = EditModalAnimation()
    
    init(viewModel: HydrationViewModel, isPresented: Binding<Bool>) {
        self.viewModel = viewModel
        self._isPresented = isPresented
        self._editableGoal = State(initialValue: viewModel.dailyGoal)
    }
    
    var body: some View {
        // Edit controls displayed inline (no blur overlay)
        editControls
            .contentShape(Rectangle())
            .onTapGesture {
                // Consume taps on edit area (prevents accidental dismissal)
            }
    }
    
    // MARK: - Edit Controls
    @ViewBuilder
    private var editControls: some View {
        HStack(spacing: 12) {
            // Main edit card
            HStack(spacing: 20) {
                // Goal display
                HStack(spacing: 4) {
                    Text("\(Int(editableGoal))")
                        .font(.custom("Quicksand-Bold", size: 18))
                        .foregroundColor(Color.textBlue)
                    
                    Text("ml")
                        .font(.custom("Quicksand-Bold", size: 18))
                        .foregroundColor(Color(hex: "#778191"))
                }
                
                // Up arrow
                Button(action: {
                    incrementGoal()
                }) {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.textBlue)
                        .frame(width: 30.615, height: 20.947)
                        //background(Color(hex: "#E3D2C8"))
                        .cornerRadius(8)
                }
                .buttonStyle(ScaleButtonStyle())
                
                // Down arrow
                Button(action: {
                    decrementGoal()
                }) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.textBlue)
                        .frame(width: 30.615, height: 20.947)
                    //background(Color(hex: "#E3D2C8"))
                        .cornerRadius(8)
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.progressBackground)
            .cornerRadius(14)
            
            // Confirm button
            Button(action: {
                confirmGoal()
            }) {
                Image(systemName: "checkmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 45, height: 45)
                    .background(Color(hex: "#111928"))
                    .cornerRadius(14)
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Actions
    private func incrementGoal() {
        withAnimation(.spring(response: animation.buttonResponse, dampingFraction: animation.buttonDamping)) {
            editableGoal += animation.goalStep
            // Limit to reasonable max
            if editableGoal > 4000 {
                editableGoal = 4000
            }
        }
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    private func decrementGoal() {
        withAnimation(.spring(response: animation.buttonResponse, dampingFraction: animation.buttonDamping)) {
            editableGoal -= animation.goalStep
            // Limit to reasonable min
            if editableGoal < 500 {
                editableGoal = 500
            }
        }
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    private func confirmGoal() {
        if editableGoal > 4000 {
            editableGoal = 4000
        }
        viewModel.updateDailyGoal(editableGoal)
        
        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        dismissModal()
    }
    
    private func dismissModal() {
        // Close edit mode (called only on confirm)
        isPresented = false
    }
}

// MARK: - Scale Button Style
struct ScaleButtonStyle: ButtonStyle {
    var response: Double = 0.3
    var damping: Double = 0.6
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: response, dampingFraction: damping), value: configuration.isPressed)
    }
}

// MARK: - Blur View
struct BlurView: UIViewRepresentable {
    var style: UIBlurEffect.Style
    
    func makeUIView(context: Context) -> UIVisualEffectView {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: style))
        return view
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: style)
    }
}

#Preview {
    ZStack {
        Color.backgroundGray
            .ignoresSafeArea()
        
        DailyGoalEditView(
            viewModel: HydrationViewModel(),
            isPresented: .constant(true)
        )
    }
}
