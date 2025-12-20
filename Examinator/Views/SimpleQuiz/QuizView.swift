import SwiftUI

struct QuizView: View {
    @ObservedObject var vm: QuizViewModel

    var body: some View {
        VStack(spacing: 24) {
            QuizHeaderView(progress: vm.progress)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)))
                .animation(.easeInOut, value: vm.currentIndex)

            Spacer(minLength: 8)

            if let question = vm.currentQuestion {
                QuizCardView(text: question.question)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)))
                    .animation(.easeInOut, value: vm.currentIndex)

                ForEach(vm.currentAnswers, id: \.self) { answer in
                    QuizAnswerButtonView(
                        text: answer,
                        state: buttonState(answer),
                        action: { vm.select(answer) }
                    )
                }
            }

            Spacer()

            HStack {
                Text("\(vm.currentIndex + 1) / \(vm.questions.count)")
                    .foregroundColor(.secondary)
                    .padding(.leading, AppStyle.horizontalPadding)

                Spacer()

                if vm.selectedAnswer != nil {
                    Button(action: { vm.nextQuestion() }) {
                        Text("Далее")
                            .fontWeight(.semibold)
                    }
                    .buttonStyle(PrimaryButtonStyle(filled: true))
                    .padding(.horizontal, AppStyle.horizontalPadding)
                } else {
                    // placeholder for alignment
                    Rectangle().fill(Color.clear).frame(width: 120, height: 44)
                        .padding(.horizontal, AppStyle.horizontalPadding)
                }
            }
            .padding(.bottom, 12)
        }
        .padding(.vertical)
    }

    private func buttonState(_ answer: String) -> AnswerState {
        guard let selected = vm.selectedAnswer,
              let question = vm.currentQuestion else {
            return .normal
        }

        if question.isCorrect(answer) {
            return .correct
        }
        if answer == selected {
            return .wrong
        }
        return .disabled
    }
}
