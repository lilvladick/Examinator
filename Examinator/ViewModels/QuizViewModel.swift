import Foundation
import Combine

final class QuizViewModel: ObservableObject {
    @Published var state: QuizState = .start
    @Published private(set) var questions: [QuizQuestion] = []
    @Published private(set) var currentIndex = 0
    @Published private(set) var score = 0
    @Published private(set) var currentAnswers: [String] = []
    @Published var selectedAnswer: String?

    @Published private(set) var elapsedTime: Int = 0
    private var timer: Timer?

    var currentQuestion: QuizQuestion? {
        currentIndex < questions.count ? questions[currentIndex] : nil
    }

    var progress: Double {
        Double(currentIndex) / Double(max(questions.count, 1))
    }

    var bestScore: Int {
        UserDefaults.standard.integer(forKey: "best_score")
    }

    init() {
        questions = QuizLoader.load()
    }

    func startQuiz() {
        score = 0
        currentIndex = 0
        elapsedTime = 0
        selectedAnswer = nil
        questions.shuffle()
        prepareAnswers()
        state = .inProgress
        startTimer()
    }

    func select(_ answer: String) {
        guard selectedAnswer == nil else { return }

        selectedAnswer = answer
        if currentQuestion?.isCorrect(answer) == true {
            score += 1
            hapticSuccess()
        }
    }

    func nextQuestion() {
        currentIndex += 1
        selectedAnswer = nil

        if currentIndex >= questions.count {
            finishQuiz()
        } else {
            prepareAnswers()
        }
    }

    private func finishQuiz() {
        stopTimer()
        saveBestScore()
        state = .finished
    }

    private func prepareAnswers() {
        guard let question = currentQuestion else { return }
        currentAnswers = question.allAnswers.shuffled()
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            self.elapsedTime += 1
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func saveBestScore() {
        if score > bestScore {
            UserDefaults.standard.set(score, forKey: "best_score")
        }
    }
}
