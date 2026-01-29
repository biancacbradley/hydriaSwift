import SwiftUI

struct PageControlView: View {
    let currentPage: Int
    let totalPages: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalPages, id: \.self) { index in
                Circle()
                    .fill(Color.black.opacity(index == currentPage ? 1.0 : 0.3))
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}

#Preview {
    PageControlView(currentPage: 0, totalPages: 2)
        .background(Color.backgroundGray)
}

