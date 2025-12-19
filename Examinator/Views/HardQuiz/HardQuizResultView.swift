import SwiftUI

struct HardQuizResultView: View {
    let score: Int
    let total: Int

    var body: some View {
        VStack(spacing: 12) {
            Text("🎉")
                .font(.system(size: 64))
                .scaleEffect(1.1)

            Text("\(score) / \(total)")
                .font(.largeTitle)
        }
    }
}
