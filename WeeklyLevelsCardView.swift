import SwiftUI

struct WeeklyLevelsCardView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @Environment(\.adaptiveLayout) var layout  // Access adaptive layout
    
    // Days of the week
    private let weekDays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    
    var body: some View {
        ZStack {
            // Card background
            RoundedRectangle(cornerRadius: Layout.CornerRadius.card)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: Layout.CornerRadius.card)
                        .stroke(Color.statsBorder, lineWidth: 1.5)
                )
            
            VStack(alignment: .leading, spacing: 16) {
                // Header with title
                HStack {
                    // Week title with calendar icon
                    HStack(spacing: 8) {
                        Text("Week")
                            .font(layout.adaptiveCardTitle)  // Adaptive font
                            .foregroundColor(Color.textBlue)
                        
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 12))
                            .foregroundColor(Color.textBlue)
                            .offset(y: -1)
                    }
                    
                    Spacer()
                }
                
                // Week days bars
                HStack(spacing: layout.deviceSize == .compact ? 4 : 8) {  // Adaptive spacing
                    ForEach(Array(weekDays.enumerated()), id: \.offset) { index, day in
                        dayBar(day: day, percentage: viewModel.weeklyLevels[index])
                    }
                }
                .frame(height: 40)
            }
            .padding(layout.statsCardPadding)  // Adaptive padding
        .frame(height: layout.statsCardHeight)  // Adaptive height
        }
        .frame(height: layout.statsCardHeight)  // Adaptive height (matches StatsCardView)
        .onAppear {
            viewModel.refreshWeeklyCycle()
        }
    }
    
    // MARK: - Day Bar
    @ViewBuilder
    private func dayBar(day: String, percentage: Double) -> some View {
        VStack(spacing: 5.935) {
            // Day label (adaptive font size)
            Text(day)
                .font(.custom("Quicksand-Medium", size: layout.dayLabelSize))
                .foregroundColor(Color(hex: "#778191"))
                .frame(maxWidth: .infinity)
            
            // Bar with fill
            ZStack(alignment: .bottom) {
                // Background bar (gray)
                RoundedRectangle(cornerRadius: 3.709, style: .continuous)
                    .fill(Color(hex: "#efefef"))
                    .frame(width: 23.738, height: 28.931)
                    .cornerRadius(3.709, corners: [.topLeft, .topRight])
                    .cornerRadius(1.484, corners: [.bottomLeft, .bottomRight])
                
                // Fill bar (blue) - only if percentage > 0
                if percentage > 0 {
                    RoundedRectangle(cornerRadius: 1.484)
                        .fill(Color(hex: "#53b5ec"))
                        .frame(width: 23.738, height: 28.931 * (percentage / 100))
                        .cornerRadius(1.484, corners: [.bottomLeft, .bottomRight])
                }
            }
        }
        .frame(width: 38.598)
    }
    
    
}

// MARK: - Corner Radius Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    WeeklyLevelsCardView(viewModel: HydrationViewModel())
        .frame(height: 150)
        .padding(10)
        .background(Color.backgroundGray)
}
