import SwiftUI

struct QuizCardView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.title3.weight(.semibold))
            .multilineTextAlignment(.center)
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: AppStyle.cardRadius)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppStyle.cardRadius)
                    .stroke(Color.primary.opacity(0.03))
            )
            .padding(.horizontal, AppStyle.horizontalPadding)
            .shadow(color: Color.black.opacity(0.02), radius: 6, x: 0, y: 4)
            .animation(.easeInOut, value: text)
    }
}
