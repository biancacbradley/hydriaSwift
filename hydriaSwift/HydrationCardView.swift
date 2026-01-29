import SwiftUI

struct HydrationCardView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @State private var showEditGoal = false
    @Environment(\.adaptiveLayout) var layout
    
    // AppStorage for the user's first name (shared with onboarding & settings)
    @AppStorage("userFirstName") private var userFirstName: String = ""
    
    var body: some View {
        ZStack {
            // Background with gradient and border
            RoundedRectangle(cornerRadius: Layout.CornerRadius.card)
                .fill(LinearGradient.mainCardGradient)
                .overlay(
                    RoundedRectangle(cornerRadius: Layout.CornerRadius.card)
                        .stroke(Color.cardBorderBlue, lineWidth: 0.5)
                )
            
            VStack(spacing: 8) {
                VStack(spacing: 6) {
                    // Title and subtitle
                    VStack(spacing: 8) {
                        Text("Hello, \(viewModel.userName)!")
                            .font(layout.adaptiveMainTitle)
                            .foregroundColor(.textBlue)
                            .tracking(-0.24)
                        
                        Text("Please, drink water")
                            .font(layout.adaptiveSubtitle)
                            .foregroundColor(.textGray)
                    }
                    .onTapGesture {
                        if showEditGoal {
                            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                                showEditGoal = false
                            }
                        }
                    }
                    
                    // Hydria Image
                    Image("hydria-01")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(
                            width: layout.hydriaImageWidth,
                            height: layout.hydriaImageHeight
                        )
                        .padding(.vertical, 10)
                        .foregroundColor(.blue.opacity(0.6))
                        .onTapGesture {
                            if showEditGoal {
                                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                                    showEditGoal = false
                                }
                            }
                        }
                }
                
                // Conditional: Edit mode or normal mode
                if showEditGoal {
                    DailyGoalEditView(
                        viewModel: viewModel,
                        isPresented: $showEditGoal
                    )
                    .transition(.scale.combined(with: .opacity))
                } else {
                    VStack(spacing: 18) {
                        // Daily Goal
                        HStack(spacing: 18) {
                            Text("Daily Goal: \(Int(viewModel.dailyGoal)) ml")
                                .font(.hydriaStatsLabel)
                                .foregroundColor(.textGray)
                            
                            Button {
                                withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                                    showEditGoal = true
                                }
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(Color.editButtonBg)
                                        .frame(width: 28, height: 28)
                                    
                                    Image(systemName: "pencil")
                                        .font(.system(size: 20))
                                        .foregroundColor(.textGray)
                                }
                            }
                        }
                        
                        // Progress Bar
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(
                                    cornerRadius: Layout.CornerRadius.progressBar
                                )
                                .fill(Color.progressBackground)
                                .frame(height: Layout.Height.progressBar)
                                
                                RoundedRectangle(
                                    cornerRadius: Layout.CornerRadius.progressBar
                                )
                                .fill(Color.progressBlue)
                                .frame(
                                    width: geometry.size.width * viewModel.progressPercentage,
                                    height: Layout.Height.progressBar
                                )
                                
                                // Animate width changes smoothly
                                .animation(.spring(response: 0.5, dampingFraction: 0.7), value: viewModel.progressPercentage)
                            }
                        }
                        .frame(height: Layout.Height.progressBar)
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, layout.cardHorizontalPadding)
            .padding(.vertical, Layout.Padding.cardVertical)
        }
        .onAppear {
            if !userFirstName.isEmpty {
                viewModel.userName = userFirstName
            }
        }
        .frame(height: layout.mainCardHeight)
    }
}

#Preview {
    HydrationCardView(viewModel: HydrationViewModel())
        .padding()
        .background(Color.backgroundGray)
}
