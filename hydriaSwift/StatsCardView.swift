import SwiftUI

struct StatsCardView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @Environment(\.adaptiveLayout) var layout  // Access adaptive layout
    
    var body: some View {
        ZStack {
            // Background with border
            RoundedRectangle(cornerRadius: Layout.CornerRadius.card)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: Layout.CornerRadius.card)
                        .stroke(Color.statsBorder, lineWidth: 1.5)
                )
            
            VStack(spacing: 8) {
                // Header
                HStack {
                    // Stats title with icon
                    HStack(spacing: 8) {
                        Text("Stats")
                            .font(layout.adaptiveCardTitle)  // Adaptive font
                            .foregroundColor(.textBlue)
                        
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.textBlue)
                            .offset(y: -1)
                    }
                    
                    Spacer()
                    
                    // Info button
                    Button(action: {
                        // Info action
                    }) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 16))
                            .foregroundColor(Color.gray.opacity(0.4))
                    }
                }
                
                // Stats Data (adaptive spacing)
                HStack(spacing: layout.statsGap) {
                    VStack(alignment: .leading, spacing: 6.709) {
                        Text("\(Int(viewModel.dailyAveragePercentage))%")
                            .font(layout.adaptiveStats)  // Adaptive font
                            .foregroundColor(.textGray)
                        
                        Text("Daily average")
                            .font(.hydriaStatsLabel)
                            .foregroundColor(.statsGray)
                    }
                    .frame(minWidth: 80, alignment: .leading)  // Flexible width
                    
                    VStack(alignment: .leading, spacing: 6.709) {
                        Text("\(Int(viewModel.averageVolume)) ml")
                            .font(layout.adaptiveStats)  // Adaptive font
                            .foregroundColor(.textGray)
                        
                        Text("Average volume")
                            .font(.hydriaStatsLabel)
                            .foregroundColor(.statsGray)
                    }
                    .frame(minWidth: 80, alignment: .leading)  // Flexible width
                    
                    Spacer()
                }
            }
            .padding(layout.statsCardPadding)  // Adaptive padding
        }
        .frame(height: layout.statsCardHeight)  // Adaptive height
    }
}

#Preview {
    StatsCardView(viewModel: HydrationViewModel())
        .padding(0)
        .background(Color.backgroundGray)
}

