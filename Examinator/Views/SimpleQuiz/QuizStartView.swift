import SwiftUI

struct QuizStartView: View {
    @ObservedObject var vm: QuizViewModel

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Text("Экзамен Калабина")
                .font(.largeTitle)
                .bold()
            Button {
                vm.startQuiz()
            } label: {
                Text("Начать")
                    .font(.title3)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(14)
            }

            Text("Лучший счет: \(vm.bestScore)")
                .foregroundColor(.secondary)
            Spacer()
        }
        .padding()
    }
}
