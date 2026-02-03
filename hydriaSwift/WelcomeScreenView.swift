//
//  WelcomeScreen.swift
//  hydriaSwift
//
//  Created by Bianca Cunha on 09/02/2026.
//

import SwiftUI

struct WelcomeScreenView: View {
    let onGetStarted: () -> Void

    @State private var animateIn = false

    var body: some View {
        NavigationStack {
            VStack {
                Spacer(minLength: 20)

                // Top image
                Image("notificationOn")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 357, height: 120)
                    .padding(.top, 0)
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : 12)
                    .animation(.easeOut(duration: 0.45).delay(0.05), value: animateIn)

                // Second image
                Image("cardOn")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 357)
                    .padding(.top, 18)
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : 12)
                    .animation(.easeOut(duration: 0.45).delay(0.12), value: animateIn)

                Spacer()

                // Button
                Button {
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                    onGetStarted()
                } label: {
                    Text("Get Started")
                }
                .buttonStyle(PrimaryButtonStyle())
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 12)
                .animation(.easeOut(duration: 0.45).delay(0.2), value: animateIn)
                .padding(.bottom, 12)

                // Privacy Policy
                NavigationLink(destination: PrivacyPolicyView()) {
                    Text("Privacy Policy")
                        .font(.caption)
                        .foregroundColor(Color(hex: "#67686A"))
                }
                .padding(.bottom, 20)
            }
            .padding(.horizontal)
            .background(Color.white)
            .onAppear {
                animateIn = true
            }
        }
    }
}

#Preview {
    WelcomeScreenView(onGetStarted: {})
}
