struct QuizQuestion {
    let question: String
    let correctAnswer: String
    let wrongAnswers: [String]

    var allAnswers: [String] {
        wrongAnswers + [correctAnswer]
    }

    func isCorrect(_ answer: String) -> Bool {
        answer == correctAnswer
    }
}
