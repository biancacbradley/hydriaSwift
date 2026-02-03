import SwiftUI

struct PrivacyPolicyView: View {

    // Optional: to dismiss if using NavigationStack
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Privacy Policy")
                    .font(.title)
                    .bold()
                    .foregroundColor(.textBlue)
                
                // Long text
                Text(longPrivacyText)
                    .font(.body)
                    .lineSpacing(4)
                    .foregroundColor(.textBlue)
            }
            .padding()
        }
        .background(Color.white)
        .ignoresSafeArea(edges: .bottom)
        .navigationTitle("Privacy Policy")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Long text
    private let longPrivacyText = """
Effective Date: 23 January 2026

Hydria (“we,” “our,” or “the App”) respects your privacy and is committed to protecting your personal data. This Privacy Policy explains how we handle information when you use Hydria, in accordance with the General Data Protection Regulation (GDPR).

1. Data Collection
Hydria does not collect any personal data. The App functions entirely on your device, and no data is transmitted to us or any third party.

2. Local Data Storage
All data you enter or generate in Hydria is stored locally on your device only. This includes any settings, usage data, or personalization preferences. No information leaves your device unless you choose to share it manually.

3. No Third-Party Sharing
We do not share, sell, or disclose any data to third parties. Since Hydria does not collect data, there is no personal information to share.

4. Cookies and Tracking
Hydria does not use cookies, analytics, or tracking technologies.

5. Your Rights
Because Hydria does not collect personal data, most GDPR rights (such as access, correction, or deletion of data stored by us) are not applicable. You remain fully in control of your local data, which can be deleted directly from your device at any time.

6. Contact Us
If you have any questions or concerns about this Privacy Policy, you can contact us at:
Email: hydria@tutanota.com
"""
}

#Preview {
    NavigationStack {
        PrivacyPolicyView()
    }
}
