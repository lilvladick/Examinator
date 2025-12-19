import Foundation
import Combine

final class HardQuizViewModel: ObservableObject {
    @Published private(set) var questions: [HardQuizQuestion]
    @Published private(set) var index = 0
    @Published private(set) var score = 0
    @Published var answers: [UUID: Any] = [:]

    init(questions: [HardQuizQuestion]) {
        self.questions = questions
    }

    var current: HardQuizQuestion {
        questions[index]
    }

    var isFinished: Bool {
        index >= questions.count
    }

    func submit(_ answer: Any) {
        let q = current
        answers[q.id] = answer

        if isCorrect(answer, for: q) {
            score += 1
        }
        index += 1
    }

    private func isCorrect(_ answer: Any, for q: HardQuizQuestion) -> Bool {
        switch q.type {
        case .singleChoice:
            return q.correctAnswerIds?.contains(answer as? Int ?? -1) ?? false

        case .multipleChoice:
            return Set(q.correctAnswerIds ?? []) == (answer as? Set<Int> ?? [])

        case .trueFalse:
            return q.correctAnswerIds == [(answer as? Bool ?? false) ? 1 : 0]

        case .open:
            guard
                let text = answer as? String,
                let keywords = q.requiredKeywords
            else { return true }

            let lower = text.lowercased()
            return keywords.allSatisfy { lower.contains($0.lowercased()) }
        }
    }
}
