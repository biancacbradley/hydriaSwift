import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = HydrationViewModel()
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            // Background
            Color.backgroundGray
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HeaderView(viewModel: viewModel)
                    .padding(.horizontal, 30)
                    .padding(.top, 4)
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Main Hydration Card
                        HydrationCardView(viewModel: viewModel)
                            .padding(.horizontal, 16)
                            .padding(.top, 16)
                            .padding(.bottom, -10)
                        
                        // Horizontal scrolling cards
                        TabView(selection: $currentPage) {
                            // Stats Card (Page 0)
                            StatsCardView(viewModel: viewModel)
                                .padding(.horizontal, 16)
                                .tag(0)
                            
                            // Weekly Levels Card (Page 1)
                            WeeklyLevelsCardView(viewModel: viewModel)
                                .padding(.horizontal, 16)
                                .tag(1)
                        }
                        .tabViewStyle(.page(indexDisplayMode: .never))
                        .frame(height: 162)
                        
                        // Page Control
                        PageControlView(currentPage: currentPage, totalPages: 2)
                            .frame(height: 16)
                            .padding(.horizontal, 30)
                    }
                }
                
                // Drink Button
                DrinkButtonView {
                    viewModel.addWaterIntake()
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 10)
            }
        }
        .adaptiveLayout()  // Enable responsive design system
    }
}

#Preview {
    ContentView()
        }

