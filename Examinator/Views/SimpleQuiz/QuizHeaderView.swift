import SwiftUI

struct QuizHeaderView: View {
    let progress: Double

    var body: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(Color.secondary.opacity(0.12))
            Capsule()
                .fill(AppStyle.accentGradient)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(width: nil)
                .mask(GeometryReader { geo in
                    Rectangle()
                        .frame(width: geo.size.width * CGFloat(max(0, min(1, progress))))
                })
                .animation(.easeInOut(duration: 0.35), value: progress)
        }
        .frame(height: 14)
        .appCard()
        .padding(.horizontal, AppStyle.horizontalPadding)
    }
}
