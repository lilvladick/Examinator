import SwiftUI

struct HardQuestionView: View {
    let question: HardQuizQuestion
    let onSubmit: (Any) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            Text(question.text)
                .font(.headline)

            switch question.type {
            case .singleChoice:
                SingleChoiceView(question: question, onSubmit: onSubmit)
            case .open:
                OpenAnswerView(question: question, onSubmit: onSubmit)
            default:
                EmptyView()
            }
        }
    }
}
