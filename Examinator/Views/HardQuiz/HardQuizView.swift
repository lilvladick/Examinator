import SwiftUI

struct HardQuizView: View {
    @StateObject private var viewModel: HardQuizViewModel

    init(folderName: String = "HardQuiz") {
        var allQuestions: [HardQuizQuestion] = []

        for i in 1...30 {
            let filename = "topic_\(i)"
            let questions = QuizLoader.load_json(from: filename)
            allQuestions.append(contentsOf: questions)
        }
        _viewModel = StateObject(wrappedValue: HardQuizViewModel(questions: allQuestions))
    }

    var body: some View {
        VStack(spacing: 24) {

            if viewModel.isFinished {
                HardQuizResultView(
                    score: viewModel.score,
                    total: viewModel.questions.count
                )
            } else {
                Text("Вопрос \(viewModel.index + 1) из \(viewModel.questions.count)")
                    .font(.caption)

                HardQuestionView(
                    question: viewModel.current,
                    onSubmit: viewModel.submit
                )
            }
        }
        .padding()
    }
}
