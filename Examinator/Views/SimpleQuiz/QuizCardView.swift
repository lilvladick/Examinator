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
                RoundedRectangle(cornerRadius: 22)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
            )
    }
}
