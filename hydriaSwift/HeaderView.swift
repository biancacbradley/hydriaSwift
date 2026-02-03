import SwiftUI

struct HeaderView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @State private var showSettings = false
    @State private var showAlerts = false
    
    var body: some View {
        HStack {
            // Leading - App Title Button
            Button(action: {
                // Action for app title/menu
            }) {
                Text("Hydria")
                    .font(.hydriaSubtitle)
                    .foregroundColor(.textBlue)
            }
            .buttonStyle(IconButtonStyle())
            
            Spacer()
            
            // Trailing - Bell and Settings
            HStack(spacing: 20) {
                Button(action: {
                    showAlerts = true
                }) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 19))
                        .foregroundColor(.textBlue.opacity(0.6))
                }
                .buttonStyle(IconButtonStyle())
                
                Button(action: {
                    showSettings = true
                }) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 21))
                        .foregroundColor(.textBlue.opacity(0.6))
                }
                .buttonStyle(IconButtonStyle())
            }
        }
        .frame(height: Layout.Height.header)
        .sheet(isPresented: $showSettings) {
            SettingsView(viewModel: viewModel)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationBackground(.white)
        }
        .sheet(isPresented: $showAlerts) {
            AlertsView(viewModel: viewModel)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
}

#Preview {
    HeaderView(viewModel: HydrationViewModel())
        .padding()
        .background(Color.backgroundGray)
}

