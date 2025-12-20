import SwiftUI

struct QuizStartView: View {
    @ObservedObject var vm: QuizViewModel

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Text("Экзамен Калабина")
                .font(.largeTitle)
                .bold()
            Button(action: { vm.startQuiz() }) {
                Text("Начать")
                    .font(.title3)
                    .fontWeight(.semibold)
            }
            .buttonStyle(PrimaryButtonStyle(filled: true))
            .padding(.horizontal, AppStyle.horizontalPadding)

            Text("Лучший счет: \(vm.bestScore)")
                .foregroundColor(.secondary)
            Spacer()
        }
        .padding()
    }
}
